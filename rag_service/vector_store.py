"""Dual-engine local Vector Store (ChromaDB + FAISS) for large ERP schemas.

All indexes and vector files live strictly inside <project_root>/rag_store/
with zero external model downloads or global OS caches.
"""

from __future__ import annotations

import json
import math
import os
import re
import time
from dataclasses import dataclass
from pathlib import Path
from typing import Any, Iterable

# Disable Chroma telemetry before importing chromadb so zero outbound traffic/cache occurs.
os.environ.setdefault("ANONYMIZED_TELEMETRY", "False")

import chromadb
from chromadb.config import Settings as ChromaSettings
import faiss
import numpy as np

from vectorizer import BilingualErpVectorizer, strip_accents

PROJECT_ROOT = Path(__file__).resolve().parent.parent
RAG_STORE_DIR = PROJECT_ROOT / "rag_store"
CHROMA_DIR = RAG_STORE_DIR / "chromadb"
FAISS_DIR = RAG_STORE_DIR / "faiss"

# Generic boilerplate columns excluded from vector embedding text (still kept in full schema/DDL).
NOISY_AUDIT_COLUMNS = {
    "timestamp", "createdby", "createdat", "modifiedby", "modifiedat",
    "customfieldid1", "customfieldid2", "customfieldid3", "customfield1",
    "customfield2", "customfield3", "parentid", "isgroup", "rowguid",
    "version", "logid", "lockflag",
}

# Master tables that connect to almost every document table; avoid pulling them blindly
# via 1-hop FK expansion unless the query or vector similarity also selects them.
LOW_SIGNAL_FK_HUBS = {
    "b00branch", "b00fiscalyear", "b00dmct", "b00docstatus", "b00user",
    "b00unit", "b20currency", "b20tax", "b00module", "b00command",
    "b00fieldlist", "b00filelist", "b00lookup", "b20unit",
}

# Bilingual table-level semantic enrichments for well-known BRAVO ERP tables.
BRAVO_TABLE_ALIASES: dict[str, str] = {
    "b00branch": "chi nhánh đơn vị cơ sở branch hạch toán A01 A02",
    "b00fiscalyear": "năm tài chính kỳ kế toán khóa sổ fiscal year",
    "b00dmct": "loại chứng từ danh mục chứng từ mã chứng từ PN PX HD PT PC PO SO VP",
    "b00docstatus": "trạng thái chứng từ đã ghi sổ nháp chờ duyệt hủy",
    "b00fieldlist": "từ điển trường dữ liệu lookup khóa ngoại relation",
    "b00filelist": "danh mục bảng dữ liệu hệ thống table metadata",
    "b00module": "phân hệ chức năng hệ thống ERP module",
    "b00command": "lệnh màn hình giao diện báo cáo command menu",
    "b00lookup": "từ điển tra cứu lookup danh mục field",
    "b00user": "người dùng tài khoản đăng nhập phân quyền user",
    "b20customer": "khách hàng nhà cung cấp đối tượng mua bán mã số thuế địa chỉ customer vendor supplier mã đối tượng tên đối tượng loại đối tượng đối tác ngừng hoạt động",
    "b20customerclass": "phân loại hạng nhóm đối tượng khách hàng VIP đại lý class",
    "b20customergroup": "nhóm khách hàng phân nhóm đối tác",
    "b20contact": "người liên hệ danh bạ điện thoại email chức vụ contact",
    "b20item": "vật tư hàng hóa sản phẩm nguyên vật liệu thành phẩm đơn vị tính giá bán giá vốn item product danh mục vật tư mặt hàng loại vật tư ngừng sử dụng thép điện nhựa bao bì hóa chất",
    "b20itemgroup": "nhóm vật tư nhóm hàng hóa phân loại sản phẩm",
    "b20itemcatg": "loại vật tư phân loại hàng hóa ngành hàng",
    "b20itemlot": "lô hàng số lô hạn sử dụng expiry batch lot",
    "b20itemprice": "bảng giá bán vật tư theo khu vực hiệu lực niêm yết price list",
    "b20itemunit": "quy đổi đơn vị tính phụ sang đơn vị chuẩn conversion unit",
    "b20location": "vị trí kệ ô chứa trong kho bin rack location",
    "b20warehouse": "kho hàng danh mục kho bãi chi nhánh kho warehouse mã kho tên kho kho đóng ngừng hoạt động",
    "b20employee": "nhân viên cán bộ nhân sự phòng ban chức vụ employee staff",
    "b20dept": "phòng ban bộ phận cơ cấu tổ chức department",
    "b20chartofaccount": "hệ thống tài khoản kế toán thông tư 200 số hiệu tài khoản nợ có đối ứng 111 112 131 156 331 511 632 642",
    "b20account": "hệ thống tài khoản kế toán thông tư 200 số hiệu tài khoản nợ có",
    "b20asset": "tài sản cố định công cụ dụng cụ nguyên giá khấu hao ngày mua giá trị còn lại tscd fixed asset",
    "b20assettranstype": "loại nghiệp vụ tài sản cố định tăng giảm khấu hao thanh lý điều chuyển tscd",
    "b30assetdoc": "chứng từ biến động tài sản cố định trích khấu hao tăng giảm điều chuyển tscd",
    "b20bank": "danh mục ngân hàng giao dịch bank",
    "b20bankaccount": "tài khoản ngân hàng số tài khoản chi nhánh ngân hàng bank account",
    "b20bom": "định mức nguyên vật liệu cấu thành sản phẩm sản xuất bom bill of materials",
    "b20bomdetail": "chi tiết nguyên vật liệu tiêu hao trong định mức bom thành phần sản phẩm",
    "b30statsdoc": "lệnh sản xuất phiếu thống kê sản lượng sản xuất thực tế theo bom",
    "b30statsdocdetail": "chi tiết lệnh sản xuất vật tư tiêu hao thành phẩm sản lượng",
    "b20costcentre": "trung tâm chi phí phân xưởng đối tượng tập hợp giá thành cost centre",
    "b20costfactor": "yếu tố chi phí giá thành nguyên vật liệu trực tiếp nhân công sản xuất chung",
    "b20expensecatg": "khoản mục chi phí chi phí quản lý bán hàng sản xuất",
    "b20ordertype": "loại đơn hàng hợp đồng phân loại giao dịch order type",
    "b20pmproject": "dự án vụ việc công trình hợp đồng theo dõi lãi lỗ project job",
    "b20job": "vụ việc công trình dự án hợp đồng thực hiện",
    "b20tax": "thuế suất GTGT VAT thuế giá trị gia tăng",
    "b20currency": "tiền tệ ngoại tệ tỷ giá VND USD currency",
    "b20currencydetail": "bảng tỷ giá quy đổi ngoại tệ theo ngày exchange rate",
    "b20cashflow": "chỉ tiêu dòng tiền lưu chuyển tiền tệ thu chi cashflow",
    "b20territory": "khu vực địa bàn vùng miền tỉnh thành",
    "b20saleschannel": "kênh bán hàng phân phối bán lẻ bán buôn",
    "b20unit": "đơn vị tính cái kg mét tấn hộp",
    "b20hrmshift": "ca làm việc hành chính ca sản xuất giờ công shift",
    "b20hrmsalarytype": "loại lương phụ cấp thưởng khoản thu nhập salary type",
    "b20stationery": "văn phòng phẩm giấy in A4 bút bi file hồ sơ tồn tối thiểu stationery",
    "b30bizdocpo": "đơn đặt hàng mua đơn mua hàng nhà cung cấp tổng tiền đơn PO purchase order",
    "b30bizdocdetailpo": "chi tiết mặt hàng đơn đặt hàng mua PO số lượng đơn giá",
    "b30bizdocso": "đơn đặt hàng bán đơn hàng bán khách hàng đơn SO sales order",
    "b30bizdocdetailso": "chi tiết mặt hàng đơn đặt hàng bán SO số lượng thành tiền",
    "b30accdocpurchase": "chứng từ hóa đơn mua hàng nhập mua công nợ nhà cung cấp phiếu mua PM phiếu nhập kho hàng mua vào nhập mua số chứng từ ngày chứng từ kho nhận hàng",
    "b30accdocpurchase1": "chi tiết hóa đơn mua hàng giá trị mua hàng vật tư nhập mua số lượng đơn giá thuế VAT dòng hàng của phiếu nhập số lượng nhập tiền nhập",
    "b30accdocsales": "chứng từ hóa đơn bán hàng doanh thu xuất bán khách hàng hóa đơn HD phiếu xuất kho hàng bán ra xuất bán số chứng từ ngày chứng từ kho giao hàng",
    "b30accdocsales1": "chi tiết hóa đơn bán hàng doanh thu bán hàng mặt hàng bán ra số lượng giá vốn dòng hàng của phiếu xuất số lượng xuất tiền xuất",
    "b30openbalance": "số dư đầu kỳ tài khoản kế toán công nợ đối tượng năm tài chính",
    "b30openinventory": "số dư tồn kho đầu kỳ vật tư hàng hóa theo kho năm tài chính tồn đầu tháng theo kỳ năm kho vật tư giá trị tiền tồn",
    "b30duedocpurchase": "công nợ phải trả nhà cung cấp hạn thanh toán số tiền đã trả còn nợ phải trả AP 331",
    "b30duedocsales": "công nợ phải thu khách hàng hóa đơn quá hạn đã thu còn phải thu chưa thu AR 131",
    "b30accdocitem": "chứng từ kho phiếu nhập kho phiếu xuất kho điều chuyển kho PN PX DC",
    "b30accdocitem1": "chi tiết phiếu nhập kho vật tư hàng hóa nhập vào kho",
    "b30accdocitem2": "chi tiết phiếu xuất kho vật tư hàng hóa xuất dùng sản xuất bán",
    "b30accdocitem3": "chi tiết phiếu điều chuyển kho luân chuyển nội bộ giữa các kho",
    "b30stockledger": "thẻ kho sổ kho nhập xuất tồn lịch sử nhập xuất chi tiết kho hàng hóa",
    "b30currentinventory": "tồn kho hiện tại số lượng tồn giá trị tồn đơn giá bình quân theo kho và vật tư",
    "b30accdoc": "chứng từ kế toán tiền mặt ngân hàng phiếu thu phiếu chi phiếu kế toán tổng hợp PT PC PK",
    "b30accdoccashreceipt": "chi tiết phiếu thu tiền mặt tiền gửi ngân hàng thu tiền khách hàng 111 112",
    "b30accdoccashpayment": "chi tiết phiếu chi thanh toán nhà cung cấp chi phí 111 112 331",
    "b30accdocjournalentry": "chi tiết phiếu kế toán bút toán tổng hợp hạch toán lương khấu hao 642 334",
    "b30accdocother": "bút toán khác đối trừ công nợ bù trừ 131 331",
    "b30generalledger": "sổ cái kế toán nhật ký chung tài khoản đối ứng phát sinh nợ có doanh thu chi phí 131 331 5111 632 642",
    "b30hrmlabourcontract": "hợp đồng lao động lương cơ bản ngày hiệu lực thời hạn nhân viên",
    "b30hrmattendance": "bảng chấm công theo dõi ngày công đi làm xác nhận chấm công nhân viên",
    "b30hrmpayroll": "bảng lương thanh toán lương tháng ngày công thực tế tăng ca overtime lương gross thực lĩnh net",
    "b30hrmdoc": "quyết định nhân sự bổ nhiệm điều chuyển khen thưởng kỷ luật",
    "b30hrmdocdetail": "chi tiết quyết định nhân sự nhân viên phòng ban liên quan",
    "b30stationeryreq": "phiếu đề nghị cấp phát văn phòng phẩm theo phòng ban nhân viên",
    "b30stationeryreqdetail": "chi tiết phiếu đề nghị cấp phát văn phòng phẩm số lượng đơn giá thành tiền",
}


def slugify_db_name(db_name: str) -> str:
    """Convert any database name into a valid ChromaDB/filename collection slug."""
    cleaned = re.sub(r"[^a-zA-Z0-9._-]+", "_", db_name.strip() or "default")
    cleaned = cleaned.strip("._-") or "default"
    return f"bravo_schema_{cleaned}"[:60]


def infer_erp_module(table_name: str, description: str = "") -> str:
    """Infer ERP functional module name for a table."""
    low = table_name.lower()
    desc_low = strip_accents(description or "")
    if "[he thong]" in desc_low or low.startswith("b00"):
        return "Hệ thống & Từ điển"
    if "stationery" in low:
        return "Hành chính - Văn phòng phẩm"
    if low.startswith("b30hrm") or "hrm" in low or low in ("b20employee", "b20dept"):
        return "Nhân sự - Tiền lương (HRM)"
    if "duedocsales" in low or "accdocsales" in low or "bizdoc" in low and "so" in low:
        return "Bán hàng & Công nợ phải thu"
    if "duedocpurchase" in low or "accdocpurchase" in low or "bizdoc" in low and "po" in low:
        return "Mua hàng & Công nợ phải trả"
    if "stock" in low or "inventory" in low or "accdocitem" in low or low in ("b20warehouse", "b20item", "b20itemgroup", "b20itemcatg", "b20bom", "b20product", "b20workprocess"):
        return "Kho & Sản xuất"
    if "generalledger" in low or "accdoc" in low or "cash" in low or low in ("b20account", "b20cashflow", "b20expensecatg", "b20asset", "b20assetgroup"):
        return "Kế toán tổng hợp & Tài sản"
    if low.startswith("b20"):
        return "Danh mục dùng chung"
    return "Nghiệp vụ ERP"


def estimate_tokens(text: str) -> int:
    """Deterministic subword-aligned token estimator (consistent across before/after comparisons)."""
    if not text:
        return 0
    return max(1, math.ceil(len(text) / 3.6))


def _parse_fk_ref(col: dict[str, Any]) -> tuple[str | None, str | None]:
    ref_t = col.get("referencesTable")
    ref_c = col.get("referencesColumn")
    if ref_t:
        return str(ref_t), str(ref_c or "id")
    fk_ref = col.get("fkRef")
    if isinstance(fk_ref, str) and fk_ref:
        # Handle "Table(Col)" from schemaService.js or "Table.Col"
        m = re.match(r"^\s*([^\s.(]+)\s*\(\s*([^)]+)\s*\)\s*$", fk_ref)
        if m:
            return m.group(1), m.group(2)
        if "." in fk_ref:
            parts = fk_ref.split(".", 1)
            return parts[0].strip(), parts[1].strip()
    return None, None


def format_table_compact_ddl(table: dict[str, Any]) -> str:
    """Format a TableSchema dict into the compact DDL string sent inside LLM prompts."""
    name = table["name"]
    desc = (table.get("description") or "").strip()
    cols = table.get("columns", [])
    col_strs: list[str] = []
    for c in cols:
        c_str = f"{c['name']} {c.get('type', 'NVARCHAR')}"
        if c.get("isPrimaryKey") or c.get("isPk"):
            c_str += " PK"
        ref_t, ref_c = _parse_fk_ref(c)
        if (c.get("isForeignKey") or c.get("isFk")) and ref_t:
            c_str += f" FK->{ref_t}.{ref_c or 'id'}"
        col_strs.append(c_str)
    header = f"CREATE TABLE dbo.{name}"
    if desc:
        header += f" /* {desc} */"
    return f"{header} (\n  " + ",\n  ".join(col_strs) + "\n);"


def build_table_semantic_profile(
    table: dict[str, Any],
    relationships: list[dict[str, Any]],
) -> str:
    """Build a focused, high-signal bilingual text representation of a table for indexing."""
    tname = table["name"]
    tlow = tname.lower()
    desc = (table.get("description") or "").strip()
    module = table.get("module") or infer_erp_module(tname, desc)
    aliases = BRAVO_TABLE_ALIASES.get(tlow, "")

    cols = table.get("columns", [])
    key_cols: list[str] = []
    biz_cols: list[str] = []
    for c in cols:
        cname = c["name"]
        clow = cname.lower()
        is_pk = bool(c.get("isPrimaryKey") or c.get("isPk"))
        is_fk = bool(c.get("isForeignKey") or c.get("isFk"))
        if is_pk or is_fk:
            ref_t, _ = _parse_fk_ref(c)
            ref = f" -> {ref_t}" if ref_t else ""
            key_cols.append(f"{cname}{ref}")
        elif clow not in NOISY_AUDIT_COLUMNS:
            biz_cols.append(cname)

    rel_hints: list[str] = []
    for rel in relationships:
        ft = rel.get("fromTable", "")
        tt = rel.get("toTable", "")
        if ft.lower() == tlow:
            rel_hints.append(f"{ft}.{rel.get('fromColumn', '')} joins {tt}.{rel.get('toColumn', '')}")
        elif tt.lower() == tlow:
            rel_hints.append(f"{tt} referenced by {ft}.{rel.get('fromColumn', '')}")

    # Repeat high-signal table identity and business summary to anchor embedding cosine similarity
    # Cap column list at 18 distinct non-redundant columns to prevent long transaction tables
    # from being diluted relative to tiny 8-column lookup tables.
    parts = [
        f"Bảng {tname} ({tname}) | Phân hệ: {module}",
        f"Mô tả nghiệp vụ: {desc or tname}",
        f"Từ khóa ERP: {aliases}" if aliases else "",
        f"Khóa chính & liên kết: {', '.join(key_cols[:12])}" if key_cols else "",
        f"Quan hệ JOIN: {'; '.join(rel_hints[:8])}" if rel_hints else "",
        f"Cột dữ liệu chính: {', '.join(biz_cols[:18])}" if biz_cols else "",
    ]
    return "\n".join(p for p in parts if p)


@dataclass
class IndexedSchemaCache:
    """In-memory fast index cache backed by ChromaDB and FAISS on disk."""

    database_name: str
    slug: str
    tables_by_name: dict[str, dict[str, Any]]
    table_ddls: dict[str, str]
    table_profiles: dict[str, str]
    relationships: list[dict[str, Any]]
    table_order: list[str]
    faiss_index: Any
    total_full_chars: int
    total_full_tokens: int
    indexed_at: float


class DualVectorSchemaStore:
    """Manages persistent ChromaDB + FAISS vector indexes inside rag_store/."""

    def __init__(self, store_dir: Path | None = None) -> None:
        self.store_dir = store_dir or RAG_STORE_DIR
        self.chroma_dir = self.store_dir / "chromadb"
        self.faiss_dir = self.store_dir / "faiss"
        self.chroma_dir.mkdir(parents=True, exist_ok=True)
        self.faiss_dir.mkdir(parents=True, exist_ok=True)

        self.vectorizer = BilingualErpVectorizer()
        self.chroma_client = chromadb.PersistentClient(
            path=str(self.chroma_dir),
            settings=ChromaSettings(anonymized_telemetry=False, allow_reset=True),
        )
        self._caches: dict[str, IndexedSchemaCache] = {}
        self._load_existing_faiss_caches()

    def _faiss_paths(self, slug: str) -> tuple[Path, Path]:
        return self.faiss_dir / f"{slug}.index", self.faiss_dir / f"{slug}.meta.json"

    def _load_existing_faiss_caches(self) -> None:
        """Warm in-memory cache from previously persisted FAISS metadata files."""
        for meta_file in self.faiss_dir.glob("*.meta.json"):
            try:
                slug = meta_file.name[: -len(".meta.json")]
                idx_file = self.faiss_dir / f"{slug}.index"
                if not idx_file.exists():
                    continue
                payload = json.loads(meta_file.read_text(encoding="utf-8"))
                # Use Python file I/O + deserialize_index so Unicode Windows paths work reliably
                raw_bytes = idx_file.read_bytes()
                faiss_index = faiss.deserialize_index(np.frombuffer(raw_bytes, dtype=np.uint8))
                db_name = payload["databaseName"]
                tables = payload["tables"]
                relationships = payload.get("relationships", [])
                tables_by_name = {t["name"]: t for t in tables}
                table_ddls = {t["name"]: format_table_compact_ddl(t) for t in tables}
                full_text = "\n\n".join(table_ddls[t["name"]] for t in tables)
                self._caches[db_name.lower()] = IndexedSchemaCache(
                    database_name=db_name,
                    slug=slug,
                    tables_by_name=tables_by_name,
                    table_ddls=table_ddls,
                    table_profiles=payload.get("profiles", {}),
                    relationships=relationships,
                    table_order=payload.get("tableOrder", [t["name"] for t in tables]),
                    faiss_index=faiss_index,
                    total_full_chars=len(full_text),
                    total_full_tokens=estimate_tokens(full_text),
                    indexed_at=float(payload.get("indexedAt", time.time())),
                )
            except Exception:
                # Ignore malformed leftover metadata files
                continue

    def get_cache(self, database_name: str) -> IndexedSchemaCache | None:
        return self._caches.get(database_name.lower())

    def list_indexed_databases(self) -> list[dict[str, Any]]:
        out: list[dict[str, Any]] = []
        for cache in self._caches.values():
            col_count = sum(len(t.get("columns", [])) for t in cache.tables_by_name.values())
            out.append({
                "databaseName": cache.database_name,
                "slug": cache.slug,
                "tableCount": len(cache.tables_by_name),
                "columnCount": col_count,
                "relationshipCount": len(cache.relationships),
                "fullSchemaChars": cache.total_full_chars,
                "fullSchemaTokens": cache.total_full_tokens,
                "chromaReady": True,
                "faissReady": True,
                "indexedAt": cache.indexed_at,
            })
        return sorted(out, key=lambda x: x["tableCount"], reverse=True)

    def index_schema(
        self,
        database_name: str,
        tables: list[dict[str, Any]],
        relationships: list[dict[str, Any]] | None = None,
    ) -> dict[str, Any]:
        """Index all schema tables into BOTH ChromaDB and FAISS persistently."""
        t0 = time.perf_counter()
        rels = relationships or []
        slug = slugify_db_name(database_name)

        table_order: list[str] = []
        profiles: list[str] = []
        metadatas: list[dict[str, Any]] = []
        ids: list[str] = []
        tables_by_name: dict[str, dict[str, Any]] = {}
        table_ddls: dict[str, str] = {}
        table_profiles: dict[str, str] = {}

        for tbl in tables:
            tname = tbl["name"]
            table_order.append(tname)
            tables_by_name[tname] = tbl
            table_ddls[tname] = format_table_compact_ddl(tbl)
            prof = build_table_semantic_profile(tbl, rels)
            table_profiles[tname] = prof
            profiles.append(prof)
            ids.append(tname)
            module = tbl.get("module") or infer_erp_module(tname, tbl.get("description", ""))
            metadatas.append({
                "tableName": tname,
                "module": module,
                "columnCount": len(tbl.get("columns", [])),
                "description": (tbl.get("description") or "")[:300],
            })

        embeddings_np = self.vectorizer.encode_batch(profiles)
        embeddings_list = embeddings_np.tolist()

        # 1. Persist into ChromaDB (recreate collection cleanly so dropped tables never linger)
        try:
            self.chroma_client.delete_collection(name=slug)
        except Exception:
            pass
        collection = self.chroma_client.create_collection(
            name=slug,
            metadata={"hnsw:space": "cosine", "database_name": database_name},
            embedding_function=None,
        )
        if ids:
            collection.add(
                ids=ids,
                embeddings=embeddings_list,
                documents=profiles,
                metadatas=metadatas,
            )

        # 2. Persist into FAISS IndexFlatIP (cosine similarity over unit vectors)
        faiss_index = faiss.IndexFlatIP(self.vectorizer.dim)
        if len(embeddings_np) > 0:
            faiss_index.add(embeddings_np)
        idx_path, meta_path = self._faiss_paths(slug)
        # Serialize via numpy bytes + Python Path I/O to avoid C++ fopen ANSI issues on Unicode paths
        serialized = faiss.serialize_index(faiss_index)
        idx_path.write_bytes(serialized.tobytes())

        full_text = "\n\n".join(table_ddls[t] for t in table_order)
        indexed_at = time.time()
        meta_path.write_text(
            json.dumps(
                {
                    "databaseName": database_name,
                    "slug": slug,
                    "indexedAt": indexed_at,
                    "tableOrder": table_order,
                    "profiles": table_profiles,
                    "tables": tables,
                    "relationships": rels,
                },
                ensure_ascii=False,
            ),
            encoding="utf-8",
        )

        self._caches[database_name.lower()] = IndexedSchemaCache(
            database_name=database_name,
            slug=slug,
            tables_by_name=tables_by_name,
            table_ddls=table_ddls,
            table_profiles=table_profiles,
            relationships=rels,
            table_order=table_order,
            faiss_index=faiss_index,
            total_full_chars=len(full_text),
            total_full_tokens=estimate_tokens(full_text),
            indexed_at=indexed_at,
        )

        elapsed_ms = round((time.perf_counter() - t0) * 1000, 2)
        col_total = sum(len(t.get("columns", [])) for t in tables)
        return {
            "ok": True,
            "databaseName": database_name,
            "slug": slug,
            "indexedTables": len(table_order),
            "indexedColumns": col_total,
            "relationshipCount": len(rels),
            "embeddingDim": self.vectorizer.dim,
            "fullSchemaChars": len(full_text),
            "fullSchemaTokens": estimate_tokens(full_text),
            "durationMs": elapsed_ms,
            "chromaPath": str(self.chroma_dir),
            "faissPath": str(idx_path),
        }

    def _expand_fk_neighbors(
        self,
        cache: IndexedSchemaCache,
        query: str,
        seed_results: list[dict[str, Any]],
        max_expanded_tables: int,
    ) -> list[dict[str, Any]]:
        """Add critical 1-hop FK/header-detail partner tables without adding hub noise."""
        selected_names = {r["tableName"] for r in seed_results}
        ordered = list(seed_results)
        if len(ordered) >= max_expanded_tables or not cache.relationships:
            return ordered

        q_norm = strip_accents(query)
        score_map = {r["tableName"]: r["score"] for r in seed_results}
        # Only expand from the strongest initial hits to preserve Precision@K
        anchor_tables = {r["tableName"] for r in seed_results[:4]}

        candidates: dict[str, tuple[float, str]] = {}
        for rel in cache.relationships:
            ft = rel.get("fromTable", "")
            tt = rel.get("toTable", "")
            if ft not in cache.tables_by_name or tt not in cache.tables_by_name:
                continue

            partner = None
            via = ""
            if ft in anchor_tables and tt not in selected_names:
                partner = tt
                via = f"{ft}.{rel.get('fromColumn', '')} -> {tt}"
            elif tt in anchor_tables and ft not in selected_names:
                partner = ft
                via = f"{ft}.{rel.get('fromColumn', '')} -> {tt}"

            if not partner:
                continue

            p_low = partner.lower()
            if p_low in LOW_SIGNAL_FK_HUBS and p_low not in q_norm:
                continue

            anchor_name = ft if partner == tt else tt
            base_score = score_map.get(anchor_name, 0.3)
            # Prioritize direct header<->detail splits (e.g. b30accdocsales <-> b30accdocsales1)
            a_low = anchor_name.lower()
            priority = base_score * 0.72
            if p_low.startswith(a_low) or a_low.startswith(p_low) or ("detail" in p_low and p_low.replace("detail", "") in a_low) or ("detail" in a_low and a_low.replace("detail", "") in p_low):
                priority += 0.45
            elif p_low in ("b20customer", "b20item", "b20warehouse", "b20employee", "b20dept", "b20chartofaccount", "b20stationery", "b20asset", "b30assetdoc"):
                priority += 0.16

            # Query-aware boost for mentioned dimension tables
            if p_low == "b20item" and any(k in q_norm for k in ("vat tu", "hang hoa", "mat hang", "san pham")):
                priority += 0.22
            elif p_low == "b20customer" and any(k in q_norm for k in ("khach hang", "nha cung cap", "doi tac")):
                priority += 0.22
            elif p_low == "b20warehouse" and "kho" in q_norm:
                priority += 0.18
            elif p_low == "b20employee" and any(k in q_norm for k in ("nhan vien", "kinh doanh", "phu trach")):
                priority += 0.20
            elif p_low == "b20dept" and any(k in q_norm for k in ("phong ban", "bo phan")):
                priority += 0.20

            prev = candidates.get(partner)
            if prev is None or priority > prev[0]:
                candidates[partner] = (priority, via)

        ranked_partners = sorted(candidates.items(), key=lambda x: x[1][0], reverse=True)
        for partner, (prio, via) in ranked_partners:
            if len(ordered) >= max_expanded_tables:
                break
            tbl = cache.tables_by_name[partner]
            module = tbl.get("module") or infer_erp_module(partner, tbl.get("description", ""))
            ordered.append({
                "tableName": partner,
                "score": round(min(0.99, prio), 4),
                "rank": len(ordered) + 1,
                "reason": "fk_expansion",
                "via": via,
                "module": module,
                "columnCount": len(tbl.get("columns", [])),
                "description": tbl.get("description") or "",
            })
            selected_names.add(partner)
        return ordered

    def search(
        self,
        database_name: str,
        query: str,
        engine: str = "chromadb",
        top_k: int = 8,
        expand_fk: bool = True,
        max_expanded_tables: int | None = None,
    ) -> dict[str, Any]:
        """Search schema tables using ChromaDB or FAISS + optional 1-hop FK graph expansion."""
        cache = self.get_cache(database_name)
        if cache is None:
            raise KeyError(f"Database '{database_name}' is not indexed yet in rag_store.")

        total_tables = len(cache.tables_by_name)
        if total_tables == 0:
            raise ValueError(f"Indexed database '{database_name}' contains 0 tables.")

        eff_k = max(1, min(top_k, total_tables))
        eff_max = max_expanded_tables or min(total_tables, max(eff_k + 4, 12))
        engine_norm = "faiss" if engine.lower().strip() == "faiss" else "chromadb"

        t0 = time.perf_counter()
        q_vec = self.vectorizer.encode_text(query)

        vector_hits: list[dict[str, Any]] = []
        if engine_norm == "faiss":
            scores, indices = cache.faiss_index.search(q_vec.reshape(1, -1), eff_k)
            for rank_idx, (doc_idx, score) in enumerate(zip(indices[0], scores[0]), start=1):
                if doc_idx < 0 or doc_idx >= len(cache.table_order):
                    continue
                tname = cache.table_order[doc_idx]
                tbl = cache.tables_by_name[tname]
                vector_hits.append({
                    "tableName": tname,
                    "score": round(float(score), 4),
                    "rank": rank_idx,
                    "reason": "vector",
                    "via": "faiss_index_flat_ip",
                    "module": tbl.get("module") or infer_erp_module(tname, tbl.get("description", "")),
                    "columnCount": len(tbl.get("columns", [])),
                    "description": tbl.get("description") or "",
                })
        else:
            collection = self.chroma_client.get_collection(name=cache.slug, embedding_function=None)
            res = collection.query(
                query_embeddings=[q_vec.tolist()],
                n_results=eff_k,
                include=["metadatas", "distances"],
            )
            hit_ids = (res.get("ids") or [[]])[0]
            hit_dists = (res.get("distances") or [[]])[0]
            for rank_idx, (tname, dist) in enumerate(zip(hit_ids, hit_dists), start=1):
                tbl = cache.tables_by_name.get(tname)
                if not tbl:
                    continue
                cosine_sim = max(-1.0, min(1.0, 1.0 - float(dist)))
                vector_hits.append({
                    "tableName": tname,
                    "score": round(cosine_sim, 4),
                    "rank": rank_idx,
                    "reason": "vector",
                    "via": "chromadb_hnsw_cosine",
                    "module": tbl.get("module") or infer_erp_module(tname, tbl.get("description", "")),
                    "columnCount": len(tbl.get("columns", [])),
                    "description": tbl.get("description") or "",
                })

        final_hits = (
            self._expand_fk_neighbors(cache, query, vector_hits, eff_max)
            if expand_fk
            else vector_hits
        )

        # Guarantee at least full set if DB is tiny (<= eff_k) without inflating counts
        retrieved_names = [h["tableName"] for h in final_hits]
        retrieved_set = set(retrieved_names)
        retrieved_tables = [cache.tables_by_name[t] for t in retrieved_names]
        retrieved_rels = [
            rel for rel in cache.relationships
            if rel.get("fromTable") in retrieved_set and rel.get("toTable") in retrieved_set
        ]

        retrieved_ddl = "\n\n".join(cache.table_ddls[t] for t in retrieved_names)
        chars_retrieved = len(retrieved_ddl)
        tokens_retrieved = estimate_tokens(retrieved_ddl) if retrieved_names else 0
        total_cols = sum(len(t.get("columns", [])) for t in cache.tables_by_name.values())
        retrieved_cols = sum(len(t.get("columns", [])) for t in retrieved_tables)
        reduction_pct = (
            round((1.0 - tokens_retrieved / cache.total_full_tokens) * 100.0, 1)
            if cache.total_full_tokens > 0
            else 0.0
        )

        elapsed_ms = round((time.perf_counter() - t0) * 1000, 2)
        return {
            "ok": True,
            "databaseName": cache.database_name,
            "engine": engine_norm,
            "query": query,
            "topK": eff_k,
            "expandFk": expand_fk,
            "retrievedHits": final_hits,
            "tables": retrieved_tables,
            "relationships": retrieved_rels,
            "metrics": {
                "latencyMs": elapsed_ms,
                "totalTablesInDb": total_tables,
                "totalColumnsInDb": total_cols,
                "retrievedTableCount": len(retrieved_tables),
                "retrievedColumnCount": retrieved_cols,
                "vectorHitCount": len(vector_hits),
                "fkExpandedCount": len(final_hits) - len(vector_hits),
                "charsFullSchema": cache.total_full_chars,
                "charsRetrieved": chars_retrieved,
                "tokensFullSchema": cache.total_full_tokens,
                "tokensRetrieved": tokens_retrieved,
                "tokenReductionPct": max(0.0, reduction_pct),
            },
        }
