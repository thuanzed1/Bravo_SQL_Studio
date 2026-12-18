"""Quantitative benchmark for Mục 2: Large-Scale ERP RAG (ChromaDB vs FAISS vs Full Schema Baseline)."""

from __future__ import annotations

import json
from dataclasses import dataclass
from pathlib import Path
from typing import Any

from sqlite_loader import load_schema_from_sqlite
from vector_store import PROJECT_ROOT, RAG_STORE_DIR, DualVectorSchemaStore


@dataclass(frozen=True)
class RagBenchmarkCase:
    id: str
    module: str
    query: str
    expected_tables: tuple[str, ...]


# 25 realistic Vietnamese ERP queries spanning all 6 modules of Bravo10R2_Demo (81 tables)
ERP_BENCHMARK_CASES: list[RagBenchmarkCase] = [
    # Module 1: Bán hàng & Công nợ phải thu
    RagBenchmarkCase(
        "Q01", "Bán hàng",
        "Thống kê doanh thu bán hàng theo từng khách hàng trong tháng 10/2026",
        ("b30accdocsales", "b30accdocsales1", "b20customer"),
    ),
    RagBenchmarkCase(
        "Q02", "Bán hàng",
        "Top 5 mặt hàng bán chạy nhất theo số lượng và doanh số bán hàng",
        ("b30accdocsales1", "b20item"),
    ),
    RagBenchmarkCase(
        "Q03", "Bán hàng",
        "Danh sách đơn đặt hàng bán (SO) chưa giao đủ hoặc đang mở theo khách hàng",
        ("b30bizdocso", "b30bizdocdetailso", "b20customer"),
    ),
    RagBenchmarkCase(
        "Q04", "Công nợ phải thu",
        "Báo cáo công nợ phải thu khách hàng quá hạn, tổng tiền phải thu, đã thu và còn nợ (OpenPaidAmount)",
        ("b30duedocsales", "b20customer"),
    ),
    RagBenchmarkCase(
        "Q05", "Bán hàng",
        "Doanh thu bán hàng phân tích theo nhân viên kinh doanh phụ trách",
        ("b30accdocsales", "b20employee"),
    ),

    # Module 2: Mua hàng & Công nợ phải trả
    RagBenchmarkCase(
        "Q06", "Mua hàng",
        "Tổng hợp giá trị mua hàng nhập kho theo từng nhà cung cấp",
        ("b30accdocpurchase", "b30accdocpurchase1", "b20customer"),
    ),
    RagBenchmarkCase(
        "Q07", "Mua hàng",
        "Theo dõi đơn đặt hàng mua (PO) và chi tiết số lượng vật tư đặt mua",
        ("b30bizdocpo", "b30bizdocdetailpo", "b20item"),
    ),
    RagBenchmarkCase(
        "Q08", "Công nợ phải trả",
        "Tra cứu công nợ phải trả nhà cung cấp (tài khoản 331) còn chưa thanh toán",
        ("b30duedocpurchase", "b20customer"),
    ),
    RagBenchmarkCase(
        "Q09", "Mua hàng",
        "Liệt kê hóa đơn mua hàng kèm thuế suất VAT đầu vào và chi tiết dòng hàng",
        ("b30accdocpurchase", "b30accdocpurchase1"),
    ),

    # Module 3: Kho & Sản xuất
    RagBenchmarkCase(
        "Q10", "Kho",
        "Xem báo cáo tồn kho hiện tại số lượng và giá trị tồn theo từng kho và mã vật tư",
        ("b30currentinventory", "b20warehouse", "b20item"),
    ),
    RagBenchmarkCase(
        "Q11", "Kho",
        "Tra cứu thẻ kho và lịch sử biến động nhập xuất vật tư trong quý 4",
        ("b30stockledger", "b20item", "b20warehouse"),
    ),
    RagBenchmarkCase(
        "Q12", "Kho",
        "Thống kê phiếu nhập kho và chi tiết vật tư nhập kho theo ngày chứng từ",
        ("b30accdocitem", "b30accdocitem1", "b20item"),
    ),
    RagBenchmarkCase(
        "Q13", "Kho",
        "Danh sách phiếu điều chuyển kho nội bộ giữa kho tổng và kho chi nhánh",
        ("b30accdocitem", "b30accdocitem3", "b20warehouse"),
    ),
    RagBenchmarkCase(
        "Q14", "Sản xuất & BOM",
        "Tra cứu định mức nguyên vật liệu (BOM) cấu thành nên từng sản phẩm sản xuất",
        ("b20bom", "b20bomdetail", "b20item"),
    ),

    # Module 4: Kế toán tổng hợp, Ngân quỹ & Chi phí
    RagBenchmarkCase(
        "Q15", "Kế toán quỹ",
        "Tổng hợp phiếu thu tiền mặt, tiền gửi ngân hàng từ khách hàng theo dòng tiền",
        ("b30accdoc", "b30accdoccashreceipt", "b20customer"),
    ),
    RagBenchmarkCase(
        "Q16", "Kế toán quỹ",
        "Danh sách phiếu chi thanh toán tiền cho nhà cung cấp và đối tác",
        ("b30accdoc", "b30accdoccashpayment", "b20customer"),
    ),
    RagBenchmarkCase(
        "Q17", "Sổ cái",
        "Sổ cái kế toán phát sinh Nợ / Có theo từng tài khoản đối ứng và ngày hạch toán",
        ("b30generalledger", "b20chartofaccount"),
    ),
    RagBenchmarkCase(
        "Q18", "Kế toán tổng hợp",
        "Tra cứu bút toán hạch toán chi phí tổng hợp cuối kỳ (PK)",
        ("b30accdoc", "b30accdocjournalentry"),
    ),

    # Module 5: Nhân sự - Tiền lương (HRM)
    RagBenchmarkCase(
        "Q19", "Nhân sự - Tiền lương",
        "Tổng hợp bảng lương tháng, ngày công làm việc, giờ tăng ca (overtime), lương Gross và Net theo phòng ban",
        ("b30hrmpayroll", "b20employee", "b20dept"),
    ),
    RagBenchmarkCase(
        "Q20", "Nhân sự - Chấm công",
        "Thống kê bảng chấm công nhân viên đã xác nhận theo từng phòng ban",
        ("b30hrmattendance", "b20employee", "b20dept"),
    ),
    RagBenchmarkCase(
        "Q21", "Nhân sự - Hợp đồng",
        "Danh sách hợp đồng lao động còn hiệu lực và mức lương cơ bản của nhân viên",
        ("b30hrmlabourcontract", "b20employee"),
    ),
    RagBenchmarkCase(
        "Q22", "Nhân sự",
        "Tra cứu quyết định nhân sự bổ nhiệm điều chuyển cán bộ nhân viên",
        ("b30hrmdoc", "b30hrmdocdetail", "b20employee"),
    ),

    # Module 6: Tài sản cố định, Văn phòng phẩm & Hệ thống
    RagBenchmarkCase(
        "Q23", "Tài sản cố định",
        "Danh mục tài sản cố định, nguyên giá và chứng từ biến động khấu hao tài sản",
        ("b20asset", "b30assetdoc", "b20assettranstype"),
    ),
    RagBenchmarkCase(
        "Q24", "Văn phòng phẩm",
        "Thống kê phiếu đề nghị cấp phát văn phòng phẩm theo phòng ban và chi tiết mặt hàng giấy in",
        ("b30stationeryreq", "b30stationeryreqdetail", "b20stationery"),
    ),
    RagBenchmarkCase(
        "Q25", "Hệ thống ERP",
        "Tra cứu từ điển loại chứng từ (b00dmct) và danh sách đơn vị chi nhánh hạch toán",
        ("b00dmct", "b00branch"),
    ),
]


def evaluate_configuration(
    store: DualVectorSchemaStore,
    database_name: str,
    engine: str,
    top_k: int,
    expand_fk: bool,
) -> dict[str, Any]:
    """Run all 25 cases under one (engine, top_k, expand_fk) configuration."""
    per_case: list[dict[str, Any]] = []
    recalls: list[float] = []
    precisions: list[float] = []
    mrrs: list[float] = []
    hit1_list: list[float] = []
    strict_hits: list[float] = []
    latencies: list[float] = []
    tokens_rag_list: list[int] = []
    reductions: list[float] = []

    tokens_full = 0
    total_tables_in_db = 0
    total_cols_in_db = 0

    for case in ERP_BENCHMARK_CASES:
        res = store.search(
            database_name=database_name,
            query=case.query,
            engine=engine,
            top_k=top_k,
            expand_fk=expand_fk,
            # Dùng đúng giới hạn mặc định của search() (max(k + 4, 12)) để bộ đo phản ánh đúng điều người dùng nhận được;
            # trước đây ở đây chặn cứng 14 nên k >= 11 cho số thấp hơn thực tế.
            max_expanded_tables=None if expand_fk else top_k,
        )
        hits = [h["tableName"] for h in res["retrievedHits"]]
        expected = list(case.expected_tables)
        expected_set = {e.lower() for e in expected}
        hits_lower = [h.lower() for h in hits]

        matched = [e for e in expected if e.lower() in set(hits_lower)]
        recall = len(matched) / len(expected) if expected else 0.0
        precision = len(matched) / len(hits) if hits else 0.0
        strict_full = 1.0 if len(matched) == len(expected) else 0.0
        hit1 = 1.0 if hits_lower and hits_lower[0] in expected_set else 0.0

        rr = 0.0
        for rank_idx, h_low in enumerate(hits_lower, start=1):
            if h_low in expected_set:
                rr = 1.0 / rank_idx
                break

        m = res["metrics"]
        tokens_full = m["tokensFullSchema"]
        total_tables_in_db = m["totalTablesInDb"]
        total_cols_in_db = m["totalColumnsInDb"]

        recalls.append(recall)
        precisions.append(precision)
        mrrs.append(rr)
        hit1_list.append(hit1)
        strict_hits.append(strict_full)
        latencies.append(m["latencyMs"])
        tokens_rag_list.append(m["tokensRetrieved"])
        reductions.append(m["tokenReductionPct"])

        per_case.append({
            "id": case.id,
            "module": case.module,
            "query": case.query,
            "expected": expected,
            "retrieved": hits,
            "vectorTopHits": [h["tableName"] for h in res["retrievedHits"] if h["reason"] == "vector"],
            "fkExpandedHits": [h["tableName"] for h in res["retrievedHits"] if h["reason"] == "fk_expansion"],
            "recall": round(recall, 4),
            "precision": round(precision, 4),
            "strictAllFound": bool(strict_full),
            "hitAt1": bool(hit1),
            "mrr": round(rr, 4),
            "latencyMs": m["latencyMs"],
            "tokensFull": tokens_full,
            "tokensRag": m["tokensRetrieved"],
            "tokenReductionPct": m["tokenReductionPct"],
        })

    n = len(ERP_BENCHMARK_CASES)
    return {
        "label": f"{engine.upper()} (top_k={top_k}, fk_expand={'on' if expand_fk else 'off'})",
        "engine": engine,
        "topK": top_k,
        "expandFk": expand_fk,
        "totalQueries": n,
        "databaseName": database_name,
        "totalTablesInDb": total_tables_in_db,
        "totalColumnsInDb": total_cols_in_db,
        "summary": {
            "avgRecall": round(sum(recalls) / n, 4),
            "strictFullSetRate": round(sum(strict_hits) / n, 4),
            "hitAt1Rate": round(sum(hit1_list) / n, 4),
            "avgPrecision": round(sum(precisions) / n, 4),
            "mrr": round(sum(mrrs) / n, 4),
            "avgLatencyMs": round(sum(latencies) / n, 2),
            "p95LatencyMs": round(sorted(latencies)[int(0.95 * (n - 1))], 2),
            "avgTokensFull": tokens_full,
            "avgTokensRag": round(sum(tokens_rag_list) / n, 1),
            "avgTokenReductionPct": round(sum(reductions) / n, 1),
        },
        "cases": per_case,
    }


def render_markdown_report(report: dict[str, Any]) -> str:
    """Render concise verifiable Markdown report into docs/rag-benchmark-report.md."""
    lines = [
        "# Báo cáo Thử nghiệm RAG Quy mô lớn (Mục 2) — ChromaDB & FAISS trên Bravo10R2_Demo",
        "",
        f"- **Cơ sở dữ liệu thử nghiệm**: `{report['databaseName']}` (lược đồ clone an toàn từ `Bravo10R2`, 100% dữ liệu demo tổng hợp)",
        f"- **Quy mô lược đồ**: **{report['totalTablesInDb']} bảng**, **{report['totalColumnsInDb']} cột** (~**{report['fullSchemaTokens']:,} tokens** / **{report['fullSchemaChars']:,} ký tự** nếu nạp toàn bộ vào prompt)",
        f"- **Vector Engine**: ChromaDB (`chromadb`) + FAISS (`faiss-cpu`), vector 384 chiều song ngữ Việt–ERP lưu cục bộ trong `rag_store/`",
        f"- **Tập câu hỏi kiểm thử**: **{report['totalQueries']} truy vấn** trải đều 6 phân hệ ERP",
        "",
        "## 1. Bảng so sánh định lượng: Full-Schema Baseline vs ChromaDB vs FAISS",
        "",
        "| Cấu hình | Recall@K | Đủ toàn bộ bảng (All-Found) | Hit@1 | Precision@K | MRR | Token Prompt TB | Giảm Token (%) | Độ trễ TB (ms) |",
        "| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: |",
        f"| Baseline (Không dùng RAG - nạp toàn bộ {report['totalTablesInDb']} bảng) | 100.0% | 100.0% | — | {round(2.5 / max(1, report['totalTablesInDb']) * 100, 1)}% | — | {report['fullSchemaTokens']:,} | 0.0% | — |",
    ]

    for cfg in report["configurations"]:
        s = cfg["summary"]
        lines.append(
            f"| {cfg['label']} | {s['avgRecall']*100:.1f}% | {s['strictFullSetRate']*100:.1f}% | "
            f"{s['hitAt1Rate']*100:.1f}% | {s['avgPrecision']*100:.1f}% | {s['mrr']:.3f} | "
            f"{s['avgTokensRag']:,.0f} | **{s['avgTokenReductionPct']:.1f}%** | {s['avgLatencyMs']:.2f} ms |"
        )

    best_chroma = next(c for c in report["configurations"] if c["engine"] == "chromadb" and c["topK"] == 8 and c["expandFk"])
    best_faiss = next(c for c in report["configurations"] if c["engine"] == "faiss" and c["topK"] == 8 and c["expandFk"])

    lines.extend([
        "",
        "## 2. Chi tiết từng truy vấn (`FAISS top_k=8 + FK Expansion`)",
        "",
        "| ID | Phân hệ | Truy vấn | Bảng kỳ vọng | Kết quả RAG (số bảng) | Recall | MRR | Giảm Token |",
        "| :--- | :--- | :--- | :--- | :--- | :---: | :---: | :---: |",
    ])
    for c in best_faiss["cases"]:
        exp_str = ", ".join(c["expected"])
        got_preview = ", ".join(c["retrieved"][:5]) + (f" (+{len(c['retrieved'])-5})" if len(c["retrieved"]) > 5 else "")
        lines.append(
            f"| {c['id']} | {c['module']} | {c['query']} | `{exp_str}` | `{got_preview}` ({len(c['retrieved'])}) | "
            f"{c['recall']*100:.0f}% | {c['mrr']:.2f} | {c['tokenReductionPct']:.1f}% |"
        )

    lines.extend([
        "",
        "## 3. Kết luận thực nghiệm",
        f"- Nạp toàn bộ {report['totalTablesInDb']} bảng ({report['totalColumnsInDb']} cột) tốn **{report['fullSchemaTokens']:,} tokens** cho mỗi lượt hỏi, dễ vượt ngưỡng context/TPM của nhiều mô hình.",
        f"- Với **ChromaDB (top_k=8 + FK Expansion)**: Recall đạt **{best_chroma['summary']['avgRecall']*100:.1f}%**, Đủ toàn bộ bảng **{best_chroma['summary']['strictFullSetRate']*100:.1f}%**, MRR **{best_chroma['summary']['mrr']:.3f}**, giảm **{best_chroma['summary']['avgTokenReductionPct']:.1f}%** token ({best_chroma['summary']['avgTokensRag']:,.0f} tokens) với độ trễ TB **{best_chroma['summary']['avgLatencyMs']:.2f} ms**.",
        f"- Với **FAISS (top_k=8 + FK Expansion)**: Recall đạt **{best_faiss['summary']['avgRecall']*100:.1f}%**, Đủ toàn bộ bảng **{best_faiss['summary']['strictFullSetRate']*100:.1f}%**, MRR **{best_faiss['summary']['mrr']:.3f}**, giảm **{best_faiss['summary']['avgTokenReductionPct']:.1f}%** token ({best_faiss['summary']['avgTokensRag']:,.0f} tokens) với độ trễ TB **{best_faiss['summary']['avgLatencyMs']:.2f} ms**.",
    ])
    return "\n".join(lines) + "\n"


def run_rag_benchmark(
    store: DualVectorSchemaStore | None = None,
    database_name: str = "Bravo10R2_Demo",
    write_files: bool = True,
    force_reindex: bool = True,
) -> dict[str, Any]:
    """Ensure Bravo10R2_Demo is indexed and evaluate ChromaDB vs FAISS across 25 queries."""
    active_store = store or DualVectorSchemaStore()
    cache = active_store.get_cache(database_name)
    if cache is None or force_reindex:
        db_path = PROJECT_ROOT / "database" / f"{database_name}.db"
        if db_path.exists():
            loaded = load_schema_from_sqlite(db_path, database_name=database_name)
            active_store.index_schema(
                database_name=database_name,
                tables=loaded["tables"],
                relationships=loaded["relationships"],
            )
            cache = active_store.get_cache(database_name)

    assert cache is not None
    configs = [
        evaluate_configuration(active_store, database_name, "chromadb", 5, False),
        evaluate_configuration(active_store, database_name, "chromadb", 8, False),
        evaluate_configuration(active_store, database_name, "chromadb", 8, True),
        evaluate_configuration(active_store, database_name, "faiss", 5, False),
        evaluate_configuration(active_store, database_name, "faiss", 8, False),
        evaluate_configuration(active_store, database_name, "faiss", 8, True),
    ]

    report = {
        "databaseName": database_name,
        "totalTablesInDb": len(cache.tables_by_name),
        "totalColumnsInDb": sum(len(t.get("columns", [])) for t in cache.tables_by_name.values()),
        "totalRelationships": len(cache.relationships),
        "fullSchemaChars": cache.total_full_chars,
        "fullSchemaTokens": cache.total_full_tokens,
        "totalQueries": len(ERP_BENCHMARK_CASES),
        "configurations": configs,
    }

    if write_files:
        RAG_STORE_DIR.mkdir(parents=True, exist_ok=True)
        out_json = RAG_STORE_DIR / "benchmark_results.json"
        out_json.write_text(json.dumps(report, ensure_ascii=False, indent=2), encoding="utf-8")
        docs_dir = PROJECT_ROOT / "docs"
        docs_dir.mkdir(parents=True, exist_ok=True)
        out_md = docs_dir / "rag-benchmark-report.md"
        out_md.write_text(render_markdown_report(report), encoding="utf-8")

    return report


if __name__ == "__main__":
    res = run_rag_benchmark(write_files=True)
    print(f"Benchmark DB: {res['databaseName']} ({res['totalTablesInDb']} tables, {res['totalColumnsInDb']} cols, full={res['fullSchemaTokens']} tokens)")
    for cfg in res["configurations"]:
        s = cfg["summary"]
        print(
            f"  {cfg['label']:42s} | Recall={s['avgRecall']*100:5.1f}% | AllFound={s['strictFullSetRate']*100:5.1f}% | "
            f"Hit@1={s['hitAt1Rate']*100:5.1f}% | MRR={s['mrr']:.3f} | Tokens={s['avgTokensRag']:6.0f} (-{s['avgTokenReductionPct']:.1f}%) | {s['avgLatencyMs']:.2f}ms"
        )
