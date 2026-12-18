"""FastAPI Vector RAG Microservice (ChromaDB + FAISS) for bravo-sql-agent."""

from __future__ import annotations

import os

# OpenBLAS/OpenMP (numpy, faiss) mỗi thư viện giữ trước khoảng 2 GB bộ nhớ cho các luồng tính toán; chỉ mục lược đồ
# chỉ vài trăm vector nên một luồng là đủ, phần bộ nhớ còn lại dành cho SQL Server. Phải đặt trước khi import numpy.
for _bien in ("OPENBLAS_NUM_THREADS", "OMP_NUM_THREADS"):
    os.environ.setdefault(_bien, "1")

import sys
from pathlib import Path
from typing import Any

# Ensure sibling imports work regardless of working directory
SERVICE_DIR = Path(__file__).resolve().parent
if str(SERVICE_DIR) not in sys.path:
    sys.path.insert(0, str(SERVICE_DIR))

import chromadb
import faiss
import uvicorn
import threading

from fastapi import FastAPI, HTTPException, Request
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import JSONResponse
from pydantic import BaseModel, Field

import perf_compare
from benchmark_rag import run_rag_benchmark
from sqlite_loader import load_schema_from_sqlite
from vector_store import PROJECT_ROOT, RAG_STORE_DIR, DualVectorSchemaStore

app = FastAPI(title="Bravo SQL Agent - Vector RAG Service", version="1.0.0")

# Cùng danh sách nguồn với máy chủ Node: trang web lạ không được gọi dịch vụ này (dịch vụ có thể kết nối SQL Server).
ALLOWED_ORIGINS = {
    o.strip()
    for o in os.environ.get("ALLOWED_ORIGINS", "http://localhost:5173,http://127.0.0.1:5173").split(",")
    if o.strip()
}


@app.middleware("http")
async def reject_foreign_origin(request: Request, call_next):
    origin = request.headers.get("origin")
    if origin and origin not in ALLOWED_ORIGINS:
        return JSONResponse(status_code=403, content={"detail": f"Nguồn {origin} không được phép gọi dịch vụ."})
    return await call_next(request)


app.add_middleware(
    CORSMiddleware,
    allow_origins=sorted(ALLOWED_ORIGINS),
    allow_methods=["GET", "POST"],
    allow_headers=["Content-Type"],
)

store = DualVectorSchemaStore()


def bootstrap_local_file_databases() -> list[str]:
    """Auto-index any SQLite .db files found inside <project_root>/database/."""
    db_dir = PROJECT_ROOT / "database"
    indexed: list[str] = []
    if not db_dir.exists():
        return indexed
    for db_file in sorted(db_dir.glob("*.db")):
        db_name = db_file.stem
        try:
            loaded = load_schema_from_sqlite(db_file, database_name=db_name)
            existing = store.get_cache(db_name)
            # Re-index if missing or table count changed
            if existing is None or len(existing.tables_by_name) != len(loaded["tables"]):
                store.index_schema(
                    database_name=db_name,
                    tables=loaded["tables"],
                    relationships=loaded["relationships"],
                )
            indexed.append(db_name)
        except Exception as err:
            print(f"[RAG Service] Warning: could not auto-index {db_file.name}: {err}", file=sys.stderr)
    return indexed


bootstrapped_dbs = bootstrap_local_file_databases()


class IndexRequest(BaseModel):
    databaseName: str = Field(..., min_length=1)
    tables: list[dict[str, Any]]
    relationships: list[dict[str, Any]] = Field(default_factory=list)


class SearchRequest(BaseModel):
    databaseName: str = Field(..., min_length=1)
    query: str = Field(..., min_length=1)
    engine: str = Field(default="chromadb")
    topK: int = Field(default=8, ge=1, le=50)
    expandFk: bool = Field(default=True)
    maxExpandedTables: int | None = Field(default=None, ge=1, le=60)


class BenchmarkRequest(BaseModel):
    databaseName: str = Field(default="Bravo10R2_Demo")
    writeFiles: bool = Field(default=False)


@app.get("/health")
def health() -> dict[str, Any]:
    return {
        "ok": True,
        "service": "vector-rag",
        "chromadbVersion": chromadb.__version__,
        "faissVersion": getattr(faiss, "__version__", "unknown"),
        "embeddingModel": "bilingual-erp-384d-local",
        "embeddingDim": store.vectorizer.dim,
        "vectorStoreDir": str(RAG_STORE_DIR),
        "indexedDatabases": store.list_indexed_databases(),
    }


@app.get("/stats")
def stats(databaseName: str | None = None) -> dict[str, Any]:
    dbs = store.list_indexed_databases()
    if databaseName:
        matched = [d for d in dbs if d["databaseName"].lower() == databaseName.lower()]
        if not matched:
            raise HTTPException(status_code=404, detail=f"Database '{databaseName}' is not indexed.")
        return {"ok": True, "database": matched[0], "vectorStoreDir": str(RAG_STORE_DIR)}
    return {"ok": True, "databases": dbs, "vectorStoreDir": str(RAG_STORE_DIR)}


@app.post("/index")
def index_endpoint(req: IndexRequest) -> dict[str, Any]:
    if not req.tables:
        raise HTTPException(status_code=400, detail="tables list must not be empty.")
    return store.index_schema(
        database_name=req.databaseName,
        tables=req.tables,
        relationships=req.relationships,
    )


@app.post("/search")
def search_endpoint(req: SearchRequest) -> dict[str, Any]:
    try:
        return store.search(
            database_name=req.databaseName,
            query=req.query,
            engine=req.engine,
            top_k=req.topK,
            expand_fk=req.expandFk,
            max_expanded_tables=req.maxExpandedTables,
        )
    except KeyError as err:
        raise HTTPException(status_code=404, detail=str(err)) from err
    except Exception as err:
        raise HTTPException(status_code=500, detail=str(err)) from err


@app.post("/benchmark")
def benchmark_endpoint(req: BenchmarkRequest) -> dict[str, Any]:
    try:
        report = run_rag_benchmark(
            store=store,
            database_name=req.databaseName,
            write_files=req.writeFiles,
        )
        return {"ok": True, "report": report}
    except Exception as err:
        raise HTTPException(status_code=500, detail=str(err)) from err


class PerfConnection(BaseModel):
    server: str = "localhost"
    database: str
    authMode: str = "windows"
    user: str = ""
    password: str = ""


class PerfCompareRequest(BaseModel):
    beforeSql: str
    afterSql: str
    runs: int = Field(default=perf_compare.DEFAULT_RUNS, ge=1, le=100)
    connection: PerfConnection


_perf_lock = threading.Lock()


@app.post("/perf/compare")
def perf_compare_endpoint(req: PerfCompareRequest) -> dict[str, Any]:
    # Mỗi lần chỉ một phép so sánh: tránh hai phép đo làm nhiễu số đo của nhau.
    if not _perf_lock.acquire(blocking=False):
        raise HTTPException(status_code=429, detail="Đang có một phép so sánh khác chạy; thử lại sau ít giây.")
    try:
        return perf_compare.compare(req.beforeSql, req.afterSql, req.connection.model_dump(), runs=req.runs)
    except perf_compare.PerfError as err:
        raise HTTPException(status_code=400, detail=str(err)) from err
    except Exception as err:
        raise HTTPException(status_code=500, detail=f"Lỗi khi đo: {type(err).__name__}") from err
    finally:
        _perf_lock.release()


if __name__ == "__main__":
    host = os.environ.get("RAG_HOST", "127.0.0.1")
    port = int(os.environ.get("RAG_PORT", "5001"))
    print(f"[RAG Service] Bootstrapped DBs: {bootstrapped_dbs} | Store: {RAG_STORE_DIR}")
    uvicorn.run(app, host=host, port=port, log_level="warning")
