"""Load TableSchema and TableRelationship structures from a local SQLite ERP file DB."""

from __future__ import annotations

import sqlite3
from pathlib import Path
from typing import Any

from vector_store import infer_erp_module


def load_schema_from_sqlite(db_path: str | Path, database_name: str | None = None) -> dict[str, Any]:
    """Extract tables, columns, descriptions, physical FKs, and b00fieldlist edges from SQLite."""
    p = Path(db_path)
    if not p.exists():
        raise FileNotFoundError(f"SQLite DB file not found: {p}")

    db_label = database_name or p.stem
    conn = sqlite3.connect(str(p))
    cur = conn.cursor()

    raw_tables = [
        r[0]
        for r in cur.execute(
            "SELECT name FROM sqlite_master WHERE type='table' AND name NOT LIKE 'sqlite_%' AND LOWER(name) != 'app_users' ORDER BY name"
        ).fetchall()
    ]
    # Sáu bảng kho cũ đã đồng bộ sang bảng BRAVO: không lập chỉ mục truy hồi cho chúng
    if any(t.lower() == "b30accdocsales1" for t in raw_tables):
        raw_tables = [t for t in raw_tables if t.lower() not in {"dmvt", "dmkho", "dmdt", "ct", "ctct", "ton_dau"}]
    t_canonical = {t.lower(): t for t in raw_tables}

    descriptions: dict[str, str] = {}
    if "b00filelist" in t_canonical:
        try:
            for tbl, desc in cur.execute(
                f'SELECT tablename, createlogcollist_ FROM "{t_canonical["b00filelist"]}"'
            ).fetchall():
                if tbl and desc:
                    descriptions[str(tbl).lower()] = str(desc)
        except sqlite3.Error:
            pass

    # Collect physical foreign keys and dictionary relations (b00fieldlist)
    fk_lookup: dict[tuple[str, str], tuple[str, str]] = {}
    rel_seen: set[tuple[str, str, str, str]] = set()
    relationships: list[dict[str, str]] = []

    def add_rel(from_t: str, from_c: str, to_t: str, to_c: str) -> None:
        # Resolve BRAVO logical view names used in b00fieldlist back to base tables
        alias_map = {
            "b30accdocsaleshdr": "b30accdocsales",
            "b30accdocpurchasehdr": "b30accdocpurchase",
            "b20customerall": "b20customer",
            "b20itemall": "b20item",
        }
        ft_key = alias_map.get(from_t.lower(), from_t.lower())
        tt_key = alias_map.get(to_t.lower(), to_t.lower())
        ft = t_canonical.get(ft_key)
        tt = t_canonical.get(tt_key)
        if not ft or not tt or ft == tt:
            return
        fc = from_c.lower()
        tc = to_c.lower()
        key = (ft, fc, tt, tc)
        if key not in rel_seen:
            rel_seen.add(key)
            relationships.append({
                "fromTable": ft,
                "fromColumn": fc,
                "toTable": tt,
                "toColumn": tc,
            })
        if (ft.lower(), fc) not in fk_lookup:
            fk_lookup[(ft.lower(), fc)] = (tt, tc)

    # Known ERP header-detail pairs in Bravo10R2 when b00fieldlist leaves parenttable_ blank
    structural_edges = [
        ("b30accdocsales1", "stt", "b30accdocsales", "stt"),
        ("b30accdocpurchase1", "stt", "b30accdocpurchase", "stt"),
        ("b30bizdocdetailpo", "bizdocid", "b30bizdocpo", "bizdocid"),
        ("b30bizdocdetailso", "bizdocid", "b30bizdocso", "bizdocid"),
        ("b30accdocitem1", "stt", "b30accdocitem", "stt"),
        ("b30accdocitem2", "stt", "b30accdocitem", "stt"),
        ("b30accdocitem3", "stt", "b30accdocitem", "stt"),
        ("b30accdoccashreceipt", "stt", "b30accdoc", "stt"),
        ("b30accdoccashpayment", "stt", "b30accdoc", "stt"),
        ("b30accdocjournalentry", "stt", "b30accdoc", "stt"),
        ("b30accdocother", "stt", "b30accdoc", "stt"),
        ("b20bomdetail", "parentid", "b20bom", "id"),
        ("b30hrmdocdetail", "hrmdocid", "b30hrmdoc", "hrmdocid"),
        ("b30statsdocdetail", "statsdocid", "b30statsdoc", "statsdocid"),
        ("b30stationeryreqdetail", "stationeryreqid", "b30stationeryreq", "id"),
        ("b30generalledger", "account", "b20chartofaccount", "code"),
        ("b30generalledger", "crspaccount", "b20chartofaccount", "code"),
        ("b20currencydetail", "currencycode", "b20currency", "code"),
        ("b30assetdoc", "assetid", "b20asset", "id"),
    ]
    for ft, fc, tt, tc in structural_edges:
        add_rel(ft, fc, tt, tc)

    for tname in raw_tables:
        for fk_row in cur.execute(f'PRAGMA foreign_key_list("{tname}")').fetchall():
            # id, seq, table, from, to, on_update, on_delete, match
            ref_tbl, from_col, to_col = fk_row[2], fk_row[3], fk_row[4]
            if ref_tbl and from_col and to_col:
                add_rel(tname, from_col, ref_tbl, to_col)

    if "b00fieldlist" in t_canonical:
        try:
            rows = cur.execute(
                f'SELECT mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_ '
                f'FROM "{t_canonical["b00fieldlist"]}"'
            ).fetchall()
            for m_tbl, m_fld, t_name, f_name, p_tbl, p_key, c_key in rows:
                if t_name and f_name and m_tbl and m_fld:
                    add_rel(str(t_name), str(f_name), str(m_tbl), str(m_fld))
                if t_name and c_key and p_tbl and p_key:
                    add_rel(str(t_name), str(c_key), str(p_tbl), str(p_key))
        except sqlite3.Error:
            pass

    tables: list[dict[str, Any]] = []
    for tname in raw_tables:
        desc = descriptions.get(tname.lower(), "")
        module = infer_erp_module(tname, desc)
        cols: list[dict[str, Any]] = []
        for col_row in cur.execute(f'PRAGMA table_info("{tname}")').fetchall():
            # cid, name, type, notnull, dflt_value, pk
            cname = str(col_row[1])
            ctype = str(col_row[2] or "NVARCHAR")
            notnull = bool(col_row[3])
            is_pk = bool(col_row[5])
            fk_target = fk_lookup.get((tname.lower(), cname.lower()))
            col_entry: dict[str, Any] = {
                "name": cname,
                "type": ctype,
                "isPrimaryKey": is_pk,
                "isForeignKey": fk_target is not None,
                "nullable": not notnull and not is_pk,
            }
            if fk_target:
                col_entry["referencesTable"] = fk_target[0]
                col_entry["referencesColumn"] = fk_target[1]
            cols.append(col_entry)

        tables.append({
            "name": tname,
            "schema": "dbo",
            "module": module,
            "description": desc,
            "columns": cols,
        })

    conn.close()
    return {
        "databaseName": db_label,
        "source": "sqlite_file",
        "dbPath": str(p),
        "tables": tables,
        "relationships": relationships,
    }
