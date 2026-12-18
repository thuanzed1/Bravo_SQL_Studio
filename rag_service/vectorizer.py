"""Deterministic local bilingual Vietnamese-ERP dense vectorizer (384-d).

Designed for offline, zero-external-cache RAG indexing and retrieval across
large ERP schemas (such as Bravo10R2's b00*/b20*/b30* tables) without downloading
remote models into global user caches.
"""

from __future__ import annotations

import hashlib
import math
import os
import re
import unicodedata
from typing import Iterable, List, Sequence

import numpy as np

EMBEDDING_DIM = 384
LEXICAL_DIM = 256
SEMANTIC_DIM = 128

_VI_TRANS = str.maketrans("đĐ", "dD")

# Bilingual Vietnamese <-> English <-> BRAVO ERP semantic concept clusters.
# Each tuple is (concept_id, weight, terms).
CONCEPT_CLUSTERS: list[tuple[str, float, tuple[str, ...]]] = [
    ("sales_revenue", 1.35, (
        "ban hang", "doanh thu", "hoa don ban", "xuat ban", "ban ra", "doanh so",
        "accdocsales", "sales", "revenue", "invoice", "hd", "5111", "gia ban",
        "chiet khau ban", "tra lai hang ban", "khach hang mua"
    )),
    ("sales_order", 1.25, (
        "don dat hang ban", "don hang ban", "dat hang ban", "hop dong ban",
        "bizdocso", "bizdocdetailso", "sales order", "so", "giao hang", "dat coc ban"
    )),
    ("ar_receivable", 1.35, (
        "cong no phai thu", "phai thu", "no khach hang", "qua han thu", "chua thu",
        "han thanh toan thu", "duedocsales", "openpaidamount", "paidamount",
        "dueamount", "131", "receivable", "overdue", "tuoi no", "doi chieu cong no thu"
    )),
    ("purchase_import", 1.35, (
        "mua hang", "nhap mua", "hoa don mua", "chung tu mua", "chi phi mua hang",
        "accdocpurchase", "purchase", "vendor invoice", "pm", "nhap khau"
    )),
    ("purchase_order", 1.50, (
        "don dat hang mua", "don mua hang", "dat hang mua", "de nghi mua",
        "bizdocpo", "bizdocdetailpo", "b30bizdocpo", "b30bizdocdetailpo",
        "purchase order", "(po)", "duyet mua"
    )),
    ("ap_payable", 1.35, (
        "cong no phai tra", "phai tra", "no nha cung cap", "chua thanh toan ncc",
        "duedocpurchase", "openpaidamount", "331", "payable", "han tra no"
    )),
    ("inventory_balance", 1.35, (
        "ton kho", "so luong ton", "ton hien tai", "ton toi thieu", "du tru kho",
        "currentinventory", "minqty", "maxqty", "on hand", "inventory", "ton dau ky",
        "ton cuoi ky", "gia tri ton kho"
    )),
    ("stock_ledger_io", 1.35, (
        "the kho", "so kho", "nhap xuat ton", "nhap kho", "xuat kho", "dieu chuyen kho",
        "chuyen kho", "kiem ke kho", "stockledger", "accdocitem", "pn", "px", "dc",
        "receiptwarehouseid", "averageunitcost", "1561", "gia von xuat"
    )),
    ("cash_bank", 1.35, (
        "thu chi", "phieu thu", "phieu chi", "tien mat", "tien gui ngan hang",
        "so quy", "dong tien", "bao no", "bao co", "ngan hang", "111", "112",
        "cashreceipt", "cashpayment", "cashflow", "accdoc", "pt", "pc", "thanh toan tien"
    )),
    ("general_ledger", 1.35, (
        "so cai", "but toan", "hach toan", "nhat ky chung", "tai khoan doi ung",
        "phat sinh no", "phat sinh co", "ket chuyen", "can doi phat sinh",
        "generalledger", "journalentry", "accdocother", "crspaccount", "debitaccount",
        "creditaccount", "pk", "gl", "642", "632", "641"
    )),
    ("chart_of_accounts", 1.35, (
        "he thong tai khoan", "tai khoan ke toan", "danh muc tai khoan", "tai khoan doi ung",
        "b20chartofaccount", "b20account", "chart of accounts", "thong tu 200", "tai khoan no co"
    )),
    ("customer_partner", 1.25, (
        "khach hang", "nha cung cap", "doi tac", "doi tuong", "nhom khach hang",
        "khu vuc", "vung mien", "kenh ban hang", "b20customer", "b20customergroup",
        "b20territory", "b20saleschannel", "customer", "vendor", "supplier", "taxcode"
    )),
    ("item_catalog", 1.25, (
        "vat tu", "hang hoa", "san pham", "mat hang", "nguyen vat lieu", "thanh pham",
        "nhom vat tu", "phan loai hang", "don vi tinh", "b20item", "b20itemgroup",
        "b20itemcatg", "b20unit", "sku", "product"
    )),
    ("warehouse_master", 1.20, (
        "danh muc kho", "kho hang", "thu kho", "b20warehouse", "warehouse", "ma kho", "ten kho"
    )),
    ("hrm_payroll", 1.35, (
        "bang luong", "tien luong", "luong thang", "luong co ban", "luong thuc linh",
        "tong thu nhap", "tang ca", "lam them gio", "bao hiem", "thu nhap ca nhan",
        "hrmpayroll", "b20hrmsalarytype", "grosssalary", "netsalary", "basesalary",
        "normal_ovt", "work_day", "payroll", "salary"
    )),
    ("hrm_attendance", 1.30, (
        "cham cong", "ngay cong", "ca lam viec", "di muon", "ve som", "nghi phep",
        "hrmattendance", "b20hrmshift", "attendance", "shift", "isconfirm"
    )),
    ("hrm_employee_contract", 1.25, (
        "nhan vien", "nhan su", "phong ban", "bo phan", "hop dong lao dong",
        "quyet dinh nhan su", "bo nhiem", "tuyen dung", "chuc danh", "tham nien",
        "b20employee", "b20dept", "b30hrmlabourcontract", "b30hrmdoc", "hrmdocdetail",
        "employee", "department", "contract"
    )),
    ("fixed_asset", 1.40, (
        "tai san co dinh", "tai san", "khau hao", "hao mon", "nguyen gia", "gia tri con lai",
        "bien dong tai san", "nghiep vu tai san", "tscd", "b20asset", "b30assetdoc",
        "b20assettranstype", "depreciation", "fixed asset"
    )),
    ("manufacturing_bom", 1.40, (
        "dinh muc nguyen vat lieu", "dinh muc san xuat", "bom", "cau thanh san pham",
        "lenh san xuat", "san luong", "b20bom", "b20bomdetail", "b30statsdoc",
        "b30statsdocdetail", "b20costcentre", "b20costfactor", "gia thanh san pham"
    )),
    ("stationery_admin", 1.40, (
        "van phong pham", "giay in", "but bi", "file ho so", "de nghi cap phat",
        "cap phat vpp", "vpp", "b20stationery", "b30stationeryreq", "b30stationeryreqdetail",
        "stationery", "stationeryid", "stationeryreqid", "minqty"
    )),
    ("cost_project_tax_currency", 1.20, (
        "khoan muc chi phi", "vu viec", "cong trinh", "du an", "thue suat", "vat",
        "tien te", "ngoai te", "ty gia", "chi phi", "b20expensecatg", "b20job",
        "b20tax", "b20currency", "b20cashflow", "dong tien"
    )),
    ("system_dictionary", 1.15, (
        "chi nhanh", "don vi co so", "nam tai chinh", "khoa so", "loai chung tu",
        "trang thai chung tu", "phan he", "man hinh", "tu dien", "cau hinh", "nguoi dung",
        "b00branch", "b00fiscalyear", "b00dmct", "b00docstatus", "b00module",
        "b00command", "b00fieldlist", "b00filelist", "b00lookup", "b00user"
    )),
    ("dmct_doctype", 1.45, (
        "loai chung tu", "danh muc chung tu", "ma chung tu", "b00dmct", "doccode"
    )),
    ("detail_line_hint", 0.90, (
        "chi tiet", "dong hang", "mat hang tren chung tu", "detail", "line", "builtinorder",
        "rowid", "quantity", "unitprice", "unitcost"
    )),
    ("header_summary_hint", 0.90, (
        "tong hop", "chung tu", "so chung tu", "ngay chung tu", "trang thai duyet",
        "docno", "docdate", "docstatus", "totalamount", "posted"
    )),
]


def strip_accents(text: str) -> str:
    """Normalize Vietnamese text into lowercase ASCII without diacritics."""
    text = text.translate(_VI_TRANS)
    decomposed = unicodedata.normalize("NFD", text)
    stripped = "".join(ch for ch in decomposed if unicodedata.category(ch) != "Mn")
    return stripped.lower()


def split_identifier_parts(token: str) -> list[str]:
    """Split snake_case, CamelCase, and BRAVO table prefixes into atomic terms."""
    parts: list[str] = []
    # Split CamelCase before digits/uppercase boundaries
    camel = re.sub(r"([a-z])([A-Z])", r"\1 \2", token)
    camel = re.sub(r"(b00|b10|b20|b30)([a-z]+)", r"\1 \2", camel, flags=re.IGNORECASE)
    for raw in re.split(r"[_\-\s./]+", camel):
        low = raw.lower().strip()
        if not low:
            continue
        parts.append(low)
        # Split composite BRAVO identifiers like accdocpurchase1 -> acc, doc, purchase
        for stem in (
            "accdoc", "bizdoc", "duedoc", "hrmdoc", "stockledger", "currentinventory",
            "generalledger", "stationeryreq", "labourcontract", "cashreceipt",
            "cashpayment", "journalentry", "costcentre", "expensecatg", "saleschannel",
            "fieldlist", "filelist", "docstatus", "attendance", "payroll",
            "customer", "warehouse", "employee", "stationery", "inventory",
            "purchase", "sales", "detail", "group", "other", "asset", "item",
            "branch", "fiscal", "currency", "workprocess", "cashflow",
            "unitprice", "unitcost", "openpaid", "paidamount", "dueamount",
            "totalamount", "amount", "quantity", "docdate", "docno", "dept", "salary"
        ):
            if stem in low and low != stem:
                parts.append(stem)
    return parts


def tokenize_bilingual(text: str) -> list[str]:
    """Extract normalized tokens, identifier stems, and 2-word phrases."""
    raw_words = re.findall(r"[0-9A-Za-zÀ-ỹà-ỹ_]+", text)
    ascii_tokens: list[str] = []
    expanded: list[str] = []
    for w in raw_words:
        norm = strip_accents(w)
        if not norm:
            continue
        ascii_tokens.append(norm)
        expanded.append(norm)
        subparts = split_identifier_parts(w)
        for sp in subparts:
            sp_norm = strip_accents(sp)
            if sp_norm and sp_norm != norm:
                expanded.append(sp_norm)

    # Bigrams and trigrams on normalized prose tokens capture Vietnamese compounds cleanly
    for i in range(len(ascii_tokens) - 1):
        expanded.append(f"{ascii_tokens[i]} {ascii_tokens[i + 1]}")
    for i in range(len(ascii_tokens) - 2):
        expanded.append(f"{ascii_tokens[i]} {ascii_tokens[i + 1]} {ascii_tokens[i + 2]}")
    return expanded


def _hash_feature(feature: str, dim: int) -> tuple[int, float]:
    digest = hashlib.blake2b(feature.encode("utf-8"), digest_size=8).digest()
    val = int.from_bytes(digest, "little")
    idx = val % dim
    sign = 1.0 if ((val >> 31) & 1) == 0 else -1.0
    return idx, sign


class BilingualErpVectorizer:
    """Fast deterministic 384-d bilingual vectorizer for Vietnamese ERP schema RAG."""

    def __init__(self, dim: int = EMBEDDING_DIM) -> None:
        self.dim = dim
        self.lexical_dim = LEXICAL_DIM
        self.semantic_dim = dim - LEXICAL_DIM
        self._compiled_clusters = [
            (cid, weight, tuple(strip_accents(t) for t in terms))
            for cid, weight, terms in CONCEPT_CLUSTERS
        ]
        # Pre-map each concept cluster across multiple orthogonal slots in the 128-d semantic slice
        self._cluster_slots: dict[str, list[tuple[int, float]]] = {}
        for cid, _, _ in self._compiled_clusters:
            slots = []
            for k in range(5):
                idx, sign = _hash_feature(f"concept::{cid}::{k}", self.semantic_dim)
                slots.append((idx, sign))
            self._cluster_slots[cid] = slots

    def encode_text(self, text: str) -> np.ndarray:
        """Encode a single text string into an L2-normalized 384-d float32 vector."""
        vec = np.zeros(self.dim, dtype=np.float32)
        if not text or not text.strip():
            return vec

        norm_full = f" {strip_accents(text)} "
        tokens = tokenize_bilingual(text)

        # 1. Lexical hashed projection (0 .. LEXICAL_DIM - 1)
        tf_counts: dict[str, float] = {}
        for tok in tokens:
            w = 1.6 if " " in tok else 1.0
            # Strongly anchor explicit BRAVO / SQL table identifiers (e.g. b00dmct, b30accdocsales1)
            if re.match(r"^b[0-3]0[a-z0-9_]+$", tok):
                w = 4.2
            tf_counts[tok] = tf_counts.get(tok, 0.0) + w

        for tok, tf in tf_counts.items():
            weight = 1.0 + math.log(tf)
            slots_for_tok = 2 if re.match(r"^b[0-3]0[a-z0-9_]+$", tok) else 1
            for s in range(slots_for_tok):
                idx, sign = _hash_feature(f"tok::{tok}::{s}", self.lexical_dim)
                vec[idx] += sign * weight
            # Add char 4-grams for standalone coding/column tokens
            if " " not in tok and len(tok) >= 5:
                for i in range(len(tok) - 3):
                    g = tok[i : i + 4]
                    c_idx, c_sign = _hash_feature(f"ng4::{g}", self.lexical_dim)
                    vec[c_idx] += c_sign * 0.25

        # 2. Semantic concept projection (LEXICAL_DIM .. EMBEDDING_DIM - 1)
        sem_slice = vec[self.lexical_dim :]
        token_set = set(tokens)
        for cid, c_weight, terms in self._compiled_clusters:
            hits = 0.0
            for term in terms:
                if " " in term:
                    if f" {term} " in norm_full or term in norm_full:
                        hits += 1.45
                elif term in token_set or (len(term) >= 5 and term in norm_full):
                    hits += 1.0
            if hits > 0.0:
                activation = c_weight * math.sqrt(min(hits, 6.0))
                for s_idx, s_sign in self._cluster_slots[cid]:
                    sem_slice[s_idx] += s_sign * activation

        # Balance lexical vs semantic slices so exact identifiers and domain semantics reinforce
        vec[: self.lexical_dim] *= 1.05
        vec[self.lexical_dim :] *= 1.05

        norm = float(np.linalg.norm(vec))
        if norm > 1e-9:
            vec /= norm
        return vec

    def encode_batch(self, texts: Sequence[str]) -> np.ndarray:
        """Encode multiple texts into an (N, 384) float32 normalized matrix."""
        if not texts:
            return np.zeros((0, self.dim), dtype=np.float32)
        mat = np.vstack([self.encode_text(t) for t in texts]).astype(np.float32)
        return mat


def try_openai_or_gemini_embeddings(
    texts: Sequence[str],
    provider: str,
    api_key: str,
    model: str | None = None,
) -> list[list[float]] | None:
    """Optional cloud neural embeddings when user explicitly provides an API key."""
    if not api_key or not texts:
        return None
    import json
    import urllib.request

    p = provider.lower().strip()
    if p == "gemini":
        emb_model = model or "text-embedding-004"
        url = f"https://generativelanguage.googleapis.com/v1beta/models/{emb_model}:batchEmbedContents?key={api_key}"
        payload = {
            "requests": [
                {"model": f"models/{emb_model}", "content": {"parts": [{"text": t[:6000]}]}}
                for t in texts
            ]
        }
        req = urllib.request.Request(
            url,
            data=json.dumps(payload).encode("utf-8"),
            headers={"Content-Type": "application/json"},
            method="POST",
        )
        with urllib.request.urlopen(req, timeout=25) as resp:
            data = json.loads(resp.read().decode("utf-8"))
        return [item["values"] for item in data.get("embeddings", [])]

    if p in ("openai", "custom"):
        emb_model = model or "text-embedding-3-small"
        base = os.environ.get("OPENAI_BASE_URL", "https://api.openai.com/v1").rstrip("/")
        url = f"{base}/embeddings"
        payload = {"model": emb_model, "input": [t[:6000] for t in texts]}
        req = urllib.request.Request(
            url,
            data=json.dumps(payload).encode("utf-8"),
            headers={
                "Content-Type": "application/json",
                "Authorization": f"Bearer {api_key}",
            },
            method="POST",
        )
        with urllib.request.urlopen(req, timeout=25) as resp:
            data = json.loads(resp.read().decode("utf-8"))
        items = sorted(data.get("data", []), key=lambda x: x["index"])
        return [item["embedding"] for item in items]

    return None
