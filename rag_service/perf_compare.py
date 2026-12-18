"""So sánh hiệu năng hai câu lệnh SQL trên SQL Server (câu gốc và câu đã tối ưu).

Mỗi lượt chạy bật SET STATISTICS IO, TIME; chạy xen kẽ hai câu, bỏ lượt đầu (kế hoạch chưa nằm trong bộ nhớ đệm),
lấy trung vị. Kế hoạch thực thi thật (SET STATISTICS XML ON) lấy ở một lượt riêng, không tính vào số đo.
Chỉ nhận lệnh đọc; mọi lượt đều nằm trong giao dịch luôn hoàn tác. Kết quả của hai câu được so như tập đa phần tử:
nhanh hơn mà ra kết quả khác thì không được coi là tối ưu.
"""

from __future__ import annotations

import collections
import decimal
import re
import statistics
import time
import xml.etree.ElementTree as ET
from typing import Any

import pyodbc

READS = re.compile(r"Table '([^']+)'\. Scan count (\d+), logical reads (\d+)")
TIMES = re.compile(r"CPU time = (\d+) ms,\s*elapsed time = (\d+) ms")
SHOWPLAN_NS = "{http://schemas.microsoft.com/sqlserver/2004/07/showplan}"

MAX_SQL_CHARS = 200_000
MAX_ROWS_COMPARED = 200_000
MAX_PLAN_BYTES = 5_000_000
MIN_RUNS, MAX_RUNS, DEFAULT_RUNS = 3, 31, 5


class PerfError(Exception):
    """Lỗi do dữ liệu đầu vào hoặc câu lệnh (khác lỗi hạ tầng)."""


# ---------------------------------------------------------------------------
# An toàn: chỉ nhận lệnh đọc
# ---------------------------------------------------------------------------

def strip_noise(sql: str) -> str:
    sql = re.sub(r"/\*.*?\*/", " ", sql, flags=re.S)
    sql = re.sub(r"--[^\n]*", " ", sql)
    return re.sub(r"N?'(?:''|[^'])*'", "''", sql)


FORBIDDEN = (r"\b(EXEC|EXECUTE|GRANT|REVOKE|DENY|BACKUP|RESTORE|SHUTDOWN|KILL|DBCC|RECONFIGURE|OPENROWSET|"
             r"OPENQUERY|OPENDATASOURCE|BULK|COMMIT|SAVE|sp_\w+|xp_\w+)\b")


def unsafe_reason(sql: str) -> str | None:
    """Trả về lý do từ chối, hoặc None nếu câu lệnh chỉ đọc (được phép ghi bảng tạm #x và biến bảng @x)."""
    code = strip_noise(sql)
    m = re.search(FORBIDDEN, code, re.I)
    if m:
        return f"từ khóa không được phép: {m.group(1)}"
    patterns = [
        r"\bINSERT\s+(?:INTO\s+)?(?!INTO\b)([\w\[\]\.#@]+)",
        r"\bUPDATE\s+(?!STATISTICS\b)([\w\[\]\.#@]+)",
        r"\bDELETE\s+(?:FROM\s+)?(?!FROM\b)([\w\[\]\.#@]+)",
        r"\bMERGE\s+(?:INTO\s+)?([\w\[\]\.#@]+)",
        r"\bTRUNCATE\s+TABLE\s+([\w\[\]\.#@]+)",
        r"\bDROP\s+TABLE\s+(?:IF\s+EXISTS\s+)?([\w\[\]\.#@]+)",
        r"\bCREATE\s+TABLE\s+([\w\[\]\.#@]+)",
        r"\bINTO\s+([\w\[\]\.#@]+)",
        r"\b(?:ALTER|CREATE|DROP)\s+(DATABASE|VIEW|PROCEDURE|PROC|FUNCTION|TRIGGER|INDEX|SCHEMA|USER|LOGIN|ROLE|TYPE|SEQUENCE|SYNONYM)\b",
    ]
    for pat in patterns:
        for m in re.finditer(pat, code, re.I):
            target = m.group(1).strip("[]")
            if not (target.startswith("#") or target.startswith("@")):
                return f"ghi vào đối tượng không phải bảng tạm: {target}"
    if re.search(r"\bALTER\s+TABLE\s+(?![#@\[]*#)", code, re.I):
        return "sửa cấu trúc bảng thật"
    return None


def clean_batch(sql: str) -> str:
    sql = re.sub(r"^\s*USE\s+\[?\w+\]?\s*;?\s*$", "", sql, flags=re.I | re.M)
    return re.sub(r"^\s*GO\s*;?\s*$", "\n", sql, flags=re.I | re.M)


# ---------------------------------------------------------------------------
# Kết nối
# ---------------------------------------------------------------------------

def connect(cfg: dict[str, Any]) -> pyodbc.Connection:
    drivers = [d for d in pyodbc.drivers() if "SQL Server" in d]
    if not drivers:
        raise PerfError("Máy chưa có ODBC Driver for SQL Server.")
    driver = (next((d for d in drivers if "18" in d), None)
              or next((d for d in drivers if "17" in d), None) or drivers[0])
    extra = "TrustServerCertificate=yes;" if ("17" in driver or "18" in driver) else ""
    server = str(cfg.get("server") or "localhost")
    database = str(cfg.get("database") or "")
    if not database:
        raise PerfError("Thiếu tên cơ sở dữ liệu.")
    for value in (server, database, str(cfg.get("user") or "")):
        if any(ch in value for ch in ";{}"):
            raise PerfError("Thông tin kết nối chứa ký tự không hợp lệ.")
    if cfg.get("authMode") == "sql" and cfg.get("user"):
        auth = f"UID={cfg['user']};PWD={{{str(cfg.get('password') or '').replace('}', '}}')}}};"
    else:
        auth = "Trusted_Connection=yes;"
    return pyodbc.connect(
        f"DRIVER={{{driver}}};SERVER={server};DATABASE={database};{auth}{extra}",
        autocommit=False, timeout=10)


# ---------------------------------------------------------------------------
# Một lượt chạy
# ---------------------------------------------------------------------------

def _is_plan_set(description) -> bool:
    return bool(description) and "showplan" in str(description[0][0]).lower()


def _run_once(conn: pyodbc.Connection, sql: str, with_plan: bool, timeout_s: int) -> dict[str, Any]:
    conn.timeout = timeout_s
    cur = conn.cursor()
    prefix = "SET NOCOUNT ON; SET STATISTICS IO ON; SET STATISTICS TIME ON;"
    if with_plan:
        prefix += " SET STATISTICS XML ON;"
    messages: list[str] = []
    rows: list[tuple] = []
    columns: list[str] | None = None
    plans: list[str] = []
    truncated = False
    try:
        t0 = time.perf_counter()
        cur.execute(prefix + "\n" + clean_batch(sql))
        messages += [m[1] for m in cur.messages]
        while True:
            if cur.description is not None:
                if _is_plan_set(cur.description):
                    for r in cur.fetchall():
                        plans.append(str(r[0]))
                else:
                    columns = [d[0] for d in cur.description]
                    rows = []  # chỉ giữ tập kết quả cuối, giống cách hiển thị kết quả
                    truncated = False
                    while True:
                        chunk = cur.fetchmany(5000)
                        if not chunk:
                            break
                        if len(rows) + len(chunk) > MAX_ROWS_COMPARED:
                            truncated = True
                            rows.extend(chunk[: max(0, MAX_ROWS_COMPARED - len(rows))])
                            break
                        rows.extend(tuple(r) for r in chunk)
            # Thông điệp STATISTICS chỉ mới sau mỗi lần nextset(); đọc lại sau fetch sẽ đếm hai lần.
            more = cur.nextset()
            messages += [m[1] for m in cur.messages]
            if not more:
                break
        wall_ms = (time.perf_counter() - t0) * 1000
    except pyodbc.Error as err:
        raise PerfError(f"SQL Server báo lỗi: {err.args[-1] if err.args else err}") from err
    finally:
        try:
            cur.close()
        finally:
            conn.rollback()
    text = "\n".join(messages)
    by_table: dict[str, dict[str, int]] = {}
    for table, scans, reads in READS.findall(text):
        t = by_table.setdefault(table, {"scans": 0, "reads": 0})
        t["scans"] += int(scans)
        t["reads"] += int(reads)
    times = TIMES.findall(text)
    return {
        "reads": sum(t["reads"] for t in by_table.values()),
        "byTable": by_table,
        "cpuMs": sum(int(c) for c, _ in times),
        "elapsedMs": sum(int(e) for _, e in times),
        "wallMs": wall_ms,
        "columns": columns or [],
        "rows": rows,
        "truncated": truncated,
        "plans": plans,
    }


def _norm_value(v: Any) -> Any:
    if isinstance(v, decimal.Decimal):
        return round(float(v), 2)
    if isinstance(v, float):
        return round(v, 2)
    if isinstance(v, str):
        return v.strip()
    if isinstance(v, (bytes, bytearray)):
        return bytes(v).hex()
    return v


def _multiset(rows: list[tuple]) -> collections.Counter:
    return collections.Counter(tuple(_norm_value(v) for v in r) for r in rows)


# ---------------------------------------------------------------------------
# Tóm tắt kế hoạch thực thi
# ---------------------------------------------------------------------------

SCAN_OPS = {"Table Scan", "Clustered Index Scan", "Index Scan"}
SEEK_OPS = {"Index Seek", "Clustered Index Seek"}


def summarize_plan(plan_xml: str) -> dict[str, Any]:
    """Rút gọn kế hoạch thực thi: phép quét/tìm, gợi ý chỉ mục thiếu, cảnh báo chuyển kiểu ngầm."""
    out: dict[str, Any] = {"scans": [], "seeks": [], "missingIndexes": [], "warnings": [], "operators": 0,
                           "estimatedCost": None}
    try:
        root = ET.fromstring(plan_xml)
    except ET.ParseError:
        return out
    ns = SHOWPLAN_NS
    cost = 0.0
    for stmt in root.iter(f"{ns}StmtSimple"):
        c = stmt.get("StatementSubTreeCost")
        if c:
            cost += float(c)
    out["estimatedCost"] = round(cost, 4) if cost else None

    for rel in root.iter(f"{ns}RelOp"):
        out["operators"] += 1
        op = rel.get("PhysicalOp") or ""
        if op not in SCAN_OPS and op not in SEEK_OPS:
            continue
        obj = next(rel.iter(f"{ns}Object"), None)
        table = ".".join(x.strip("[]") for x in (obj.get("Schema"), obj.get("Table")) if x) if obj is not None else "?"
        index = (obj.get("Index") or "").strip("[]") if obj is not None else ""
        actual = 0
        for rt in rel.iter(f"{ns}RunTimeCountersPerThread"):
            actual += int(float(rt.get("ActualRows") or 0))
        entry = {"table": table, "index": index, "op": op, "rows": actual,
                 "estimatedRows": round(float(rel.get("EstimateRows") or 0), 1)}
        (out["scans"] if op in SCAN_OPS else out["seeks"]).append(entry)

    for grp in root.iter(f"{ns}MissingIndexGroup"):
        impact = grp.get("Impact")
        for mi in grp.iter(f"{ns}MissingIndex"):
            cols: dict[str, list[str]] = {"EQUALITY": [], "INEQUALITY": [], "INCLUDE": []}
            for cg in mi.iter(f"{ns}ColumnGroup"):
                cols.setdefault(cg.get("Usage") or "", []).extend(
                    (c.get("Name") or "").strip("[]") for c in cg.iter(f"{ns}Column"))
            out["missingIndexes"].append({
                "table": f"{(mi.get('Schema') or '').strip('[]')}.{(mi.get('Table') or '').strip('[]')}".strip("."),
                "impact": float(impact) if impact else None,
                "equality": cols["EQUALITY"], "inequality": cols["INEQUALITY"], "include": cols["INCLUDE"],
            })

    seen: set[str] = set()
    for w in root.iter(f"{ns}PlanAffectingConvert"):
        issue = w.get("ConvertIssue") or ""
        expr = w.get("Expression") or ""
        key = f"{issue}|{expr}"
        if key in seen:
            continue
        seen.add(key)
        kind = "Chuyển kiểu ngầm làm kế hoạch không dùng được chỉ mục (Seek Plan)" if issue == "Seek Plan" \
            else "Chuyển kiểu ngầm ảnh hưởng ước lượng số dòng (Cardinality Estimate)"
        out["warnings"].append({"type": "implicit-conversion", "message": kind, "expression": expr})
    for w in root.iter(f"{ns}ColumnsWithNoStatistics"):
        cols = ", ".join((c.get("Column") or "") for c in w)
        out["warnings"].append({"type": "no-statistics", "message": "Cột chưa có thống kê", "expression": cols})
    for w in root.iter(f"{ns}SpillToTempDb"):
        out["warnings"].append({"type": "spill", "message": "Phép sắp xếp/băm tràn ra tempdb", "expression": ""})
    return out


# ---------------------------------------------------------------------------
# Hàm chính
# ---------------------------------------------------------------------------

def _median(values: list[float]) -> float:
    return round(float(statistics.median(values)), 1)


def _change_pct(before: float, after: float) -> float | None:
    if not before:
        return None
    return round((after - before) / before * 100, 1)


def compare(before_sql: str, after_sql: str, cfg: dict[str, Any], runs: int = DEFAULT_RUNS,
            timeout_s: int = 60) -> dict[str, Any]:
    for label, sql in (("câu gốc", before_sql), ("câu đã tối ưu", after_sql)):
        if not isinstance(sql, str) or not sql.strip():
            raise PerfError(f"Thiếu {label}.")
        if len(sql) > MAX_SQL_CHARS:
            raise PerfError(f"{label.capitalize()} quá dài (tối đa {MAX_SQL_CHARS} ký tự).")
        reason = unsafe_reason(sql)
        if reason:
            raise PerfError(f"Chỉ so sánh lệnh đọc. {label.capitalize()} bị từ chối: {reason}.")
    runs = max(MIN_RUNS, min(MAX_RUNS, int(runs)))

    conn = connect(cfg)
    try:
        sides = {"before": before_sql, "after": after_sql}
        # Lượt 0: lấy kế hoạch thật + làm nóng bộ nhớ đệm; không tính vào số đo.
        warm = {k: _run_once(conn, s, True, timeout_s) for k, s in sides.items()}
        samples: dict[str, list[dict[str, Any]]] = {"before": [], "after": []}
        last: dict[str, dict[str, Any]] = {}
        for _ in range(runs):
            for key, sql in sides.items():  # xen kẽ để hai câu chịu cùng điều kiện nền
                r = _run_once(conn, sql, False, timeout_s)
                samples[key].append({k: r[k] for k in ("reads", "cpuMs", "elapsedMs", "wallMs")})
                last[key] = r  # chỉ giữ tập kết quả của lượt cuối để đối chiếu
    finally:
        conn.close()

    def summarize(key: str) -> dict[str, Any]:
        s = samples[key]
        plan_xml = next(iter(warm[key]["plans"]), "")
        plan_xml_full = plan_xml if len(plan_xml.encode("utf-8")) <= MAX_PLAN_BYTES else ""
        plan = summarize_plan(plan_xml) if plan_xml else None
        return {
            "reads": _median([x["reads"] for x in s]),
            "cpuMs": _median([x["cpuMs"] for x in s]),
            "elapsedMs": _median([x["elapsedMs"] for x in s]),
            "wallMs": _median([x["wallMs"] for x in s]),
            "byTable": last[key]["byTable"],
            "rowCount": len(last[key]["rows"]),
            "columns": last[key]["columns"],
            "plan": plan,
            "planXml": plan_xml_full,
        }

    b, a = summarize("before"), summarize("after")
    truncated = last["before"]["truncated"] or last["after"]["truncated"]
    if truncated:
        same: bool | None = None
    elif len(last["before"]["columns"]) != len(last["after"]["columns"]):
        same = False
    else:
        same = _multiset(last["before"]["rows"]) == _multiset(last["after"]["rows"])

    notes: list[str] = []
    if same is False:
        notes.append("Hai câu cho tập kết quả khác nhau: số đo hiệu năng không có giá trị so sánh.")
    elif same is None:
        notes.append(f"Kết quả vượt {MAX_ROWS_COMPARED:,} dòng nên chưa đối chiếu được; hãy thu hẹp điều kiện lọc.")
    if b["rowCount"] == 0 and a["rowCount"] == 0:
        notes.append("Cả hai câu đều trả về 0 dòng: bộ lọc có thể chưa khớp dữ liệu, số đo ít ý nghĩa.")

    return {
        "ok": True,
        "database": cfg.get("database"),
        "runs": runs,
        "sameResult": same,
        "before": b,
        "after": a,
        "change": {
            "reads": _change_pct(b["reads"], a["reads"]),
            "cpuMs": _change_pct(b["cpuMs"], a["cpuMs"]),
            "elapsedMs": _change_pct(b["elapsedMs"], a["elapsedMs"]),
        },
        "notes": notes,
        "method": (f"{runs} lượt xen kẽ sau 1 lượt làm nóng, lấy trung vị; bộ nhớ đệm nóng; "
                   "mọi lượt nằm trong giao dịch hoàn tác."),
    }
