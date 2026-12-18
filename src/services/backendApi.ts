import type {
  TableSchema,
  TableRelationship,
  LiveExecutionOutcome,
  PerfCompareResult,
  AiKeyStatus,
  AiProvider,
  AiQuotaSnapshot,
  RagEngineType,
  RagRetrievedHit,
  RagTelemetry,
  AuthUser
} from '../types';

let unauthorizedHandler: (() => void) | null = null;

export function setOnUnauthorized(handler: (() => void) | null) {
  unauthorizedHandler = handler;
}

async function apiFetch(input: RequestInfo | URL, init: RequestInit = {}): Promise<Response> {
  const res = await fetch(input, { ...init, credentials: 'include' });
  if (res.status === 401) {
    unauthorizedHandler?.();
  }
  return res;
}

export async function fetchCurrentUser(): Promise<{
  authenticated: boolean;
  user?: AuthUser;
  errorMessage?: string;
}> {
  try {
    const res = await fetch('/api/auth/me', {
      credentials: 'include',
      signal: AbortSignal.timeout(6000)
    });
    const data = await res.json().catch(() => ({}));
    if (res.ok && data?.authenticated && data?.user) {
      return { authenticated: true, user: data.user as AuthUser };
    }
    return { authenticated: false, errorMessage: data?.errorMessage };
  } catch {
    return { authenticated: false, errorMessage: 'Không kết nối được tới máy chủ xác thực.' };
  }
}

export async function loginWithCredentials(
  username: string,
  password: string
): Promise<{ ok: true; user: AuthUser } | { ok: false; errorMessage: string }> {
  try {
    const res = await fetch('/api/auth/login', {
      method: 'POST',
      credentials: 'include',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ username, password }),
      signal: AbortSignal.timeout(12000)
    });
    const data = await res.json().catch(() => ({}));
    if (!res.ok || !data?.ok || !data?.user) {
      return {
        ok: false,
        errorMessage: data?.errorMessage || `Đăng nhập thất bại (HTTP ${res.status})`
      };
    }
    return { ok: true, user: data.user as AuthUser };
  } catch (err: any) {
    return {
      ok: false,
      errorMessage:
        err?.name === 'TimeoutError'
          ? 'Máy chủ xác thực phản hồi quá lâu.'
          : 'Không kết nối được máy chủ nội bộ (cổng 5000). Hãy chạy npm run dev.'
    };
  }
}

export async function logoutSession(): Promise<void> {
  try {
    await fetch('/api/auth/logout', {
      method: 'POST',
      credentials: 'include',
      signal: AbortSignal.timeout(5000)
    });
  } catch {
    // Ignore network error during logout cleanup
  }
}

export interface DbStatusResponse {
  success: boolean;
  serverName?: string;
  currentDb?: string;
  engine?: string;
  tableCount?: number;
  latencyMs?: number;
  message?: string;
  activeConfig?: {
    server: string;
    database: string;
    authMode: string;
  };
}

export interface LiveSchemaResponse {
  databaseName: string;
  tables: TableSchema[];
  relationships: TableRelationship[];
  source: 'live-sql-server' | 'sqlite-file';
}

export interface IndexedDbStat {
  databaseName: string;
  slug: string;
  tableCount: number;
  columnCount: number;
  relationshipCount: number;
  fullSchemaChars: number;
  fullSchemaTokens: number;
  chromaReady: boolean;
  faissReady: boolean;
  indexedAt: number;
}

export interface RagHealthResponse {
  ok: boolean;
  service?: string;
  chromadbVersion?: string;
  faissVersion?: string;
  embeddingModel?: string;
  embeddingDim?: number;
  vectorStoreDir?: string;
  indexedDatabases: IndexedDbStat[];
  error?: string;
}

export interface RagIndexResponse {
  ok: boolean;
  databaseName: string;
  indexedTables: number;
  indexedColumns: number;
  relationshipCount: number;
  fullSchemaTokens: number;
  durationMs: number;
  error?: string;
}

export interface RagSearchResponse {
  ok: boolean;
  databaseName: string;
  engine: RagEngineType;
  query: string;
  topK: number;
  expandFk: boolean;
  retrievedHits: RagRetrievedHit[];
  tables: TableSchema[];
  relationships: TableRelationship[];
  metrics: {
    latencyMs: number;
    totalTablesInDb: number;
    totalColumnsInDb: number;
    retrievedTableCount: number;
    retrievedColumnCount: number;
    vectorHitCount: number;
    fkExpandedCount: number;
    charsFullSchema: number;
    charsRetrieved: number;
    tokensFullSchema: number;
    tokensRetrieved: number;
    tokenReductionPct: number;
  };
}

export interface RagBenchmarkConfigResult {
  label: string;
  engine: string;
  topK: number;
  expandFk: boolean;
  totalQueries: number;
  summary: {
    avgRecall: number;
    strictFullSetRate: number;
    hitAt1Rate: number;
    avgPrecision: number;
    mrr: number;
    avgLatencyMs: number;
    p95LatencyMs: number;
    avgTokensFull: number;
    avgTokensRag: number;
    avgTokenReductionPct: number;
  };
}

export interface RagBenchmarkReport {
  databaseName: string;
  totalTablesInDb: number;
  totalColumnsInDb: number;
  totalRelationships: number;
  fullSchemaChars: number;
  fullSchemaTokens: number;
  totalQueries: number;
  configurations: RagBenchmarkConfigResult[];
}

export async function checkBackendStatus(): Promise<DbStatusResponse> {
  try {
    const res = await apiFetch('/api/db/status', { signal: AbortSignal.timeout(4000) });
    if (!res.ok) {
      return { success: false, message: `Server HTTP ${res.status}` };
    }
    return await res.json();
  } catch (err: any) {
    return { success: false, message: err.message || 'Không thể kết nối tới Backend' };
  }
}

export async function fetchLiveSchemaFromDb(forceRefresh = false): Promise<LiveSchemaResponse | null> {
  try {
    const url = forceRefresh ? '/api/db/schema?refresh=1' : '/api/db/schema';
    const res = await apiFetch(url, { signal: AbortSignal.timeout(45000) });
    if (!res.ok) return null;
    return await res.json();
  } catch (err) {
    console.warn('fetchLiveSchemaFromDb error:', err);
    return null;
  }
}

/**
 * Chạy SQL qua máy chủ. `mode`:
 *  - 'auto' (mặc định): lệnh thay đổi dữ liệu/cấu trúc KHÔNG được chạy, máy chủ trả `needsConfirmation`;
 *  - 'dry-run': chạy trong giao dịch rồi hoàn tác;
 *  - 'commit': chạy thật và lưu (chỉ gọi sau khi người dùng đã xác nhận).
 */
export interface SqlCheckOutcome {
  ok: boolean;
  checked: boolean;
  errorMessage?: string;
}

/** Kiểm tra câu lệnh với CSDL mà không thực thi. Không kiểm tra được thì trả checked = false, không chặn luồng chính. */
export async function checkSqlOnServer(sql: string, database?: string): Promise<SqlCheckOutcome> {
  try {
    const res = await apiFetch('/api/db/check', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ sql, database }),
      signal: AbortSignal.timeout(20000)
    });
    if (!res.ok) return { ok: true, checked: false };
    return await res.json();
  } catch {
    return { ok: true, checked: false };
  }
}

export async function executeSqlOnLiveDb(
  sql: string,
  database?: string,
  mode: 'auto' | 'dry-run' | 'commit' = 'auto'
): Promise<LiveExecutionOutcome> {
  try {
    const res = await apiFetch('/api/db/execute', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ sql, database, mode }),
      signal: AbortSignal.timeout(30000)
    });

    const data = await res.json();
    if (data.status === 'needs-confirmation') {
      return {
        columns: [],
        rows: [],
        rowCount: 0,
        executionTimeSec: 0,
        status: 'error',
        errorMessage: data.errorMessage,
        needsConfirmation: true,
        reasons: data.reasons || []
      };
    }
    if (!res.ok || data.status === 'error') {
      return {
        columns: [],
        rows: [],
        rowCount: 0,
        executionTimeSec: data.executionTimeSec || 0,
        status: 'error',
        errorMessage: data.errorMessage || data.error || `HTTP ${res.status}`
      };
    }

    return {
      columns: data.columns || [],
      rows: data.rows || [],
      rowCount: data.rowCount || 0,
      executionTimeSec: data.executionTimeSec || 0,
      status: 'success',
      dryRun: data.dryRun === true,
      notice: data.notice
    };
  } catch (err: any) {
    return {
      columns: [],
      rows: [],
      rowCount: 0,
      executionTimeSec: 0,
      status: 'error',
      errorMessage: err.message || 'Lỗi kết nối tới Backend SQL Server'
    };
  }
}

export async function listDatabasesFromDb(): Promise<string[]> {
  try {
    const res = await apiFetch('/api/db/databases', { signal: AbortSignal.timeout(5000) });
    if (!res.ok) return [];
    const data = await res.json();
    return data.databases || [];
  } catch {
    return [];
  }
}

export async function switchActiveDatabase(database: string): Promise<boolean> {
  try {
    const res = await apiFetch('/api/db/config', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ database })
    });
    const data = await res.json();
    return Boolean(data.success);
  } catch {
    return false;
  }
}

export async function checkRagHealth(): Promise<RagHealthResponse> {
  try {
    const res = await apiFetch('/api/rag/health', { signal: AbortSignal.timeout(12000) });
    const data = await res.json();
    return data;
  } catch (err: any) {
    return {
      ok: false,
      indexedDatabases: [],
      error: err?.message || 'Vector RAG Service chưa khả dụng'
    };
  }
}

export async function indexSchemaInVectorDb(
  databaseName: string,
  tables?: TableSchema[],
  relationships?: TableRelationship[]
): Promise<RagIndexResponse | null> {
  try {
    const res = await apiFetch('/api/rag/index', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ databaseName, tables, relationships }),
      signal: AbortSignal.timeout(30000)
    });
    if (!res.ok) return null;
    return await res.json();
  } catch {
    return null;
  }
}

export async function searchSchemaWithVectorRag(
  databaseName: string,
  query: string,
  engine: RagEngineType = 'chromadb',
  topK = 8,
  expandFk = true
): Promise<(RagSearchResponse & { telemetry: RagTelemetry }) | null> {
  try {
    const res = await apiFetch('/api/rag/search', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ databaseName, query, engine, topK, expandFk }),
      signal: AbortSignal.timeout(10000)
    });
    if (!res.ok) return null;
    const data: RagSearchResponse = await res.json();
    if (!data?.ok) return null;

    const telemetry: RagTelemetry = {
      engine: data.engine,
      databaseName: data.databaseName,
      topK: data.topK,
      expandFk: data.expandFk,
      latencyMs: data.metrics.latencyMs,
      totalTablesInDb: data.metrics.totalTablesInDb,
      totalColumnsInDb: data.metrics.totalColumnsInDb,
      retrievedTableCount: data.metrics.retrievedTableCount,
      retrievedColumnCount: data.metrics.retrievedColumnCount,
      tokensFullSchema: data.metrics.tokensFullSchema,
      tokensRetrieved: data.metrics.tokensRetrieved,
      tokenReductionPct: data.metrics.tokenReductionPct,
      retrievedHits: data.retrievedHits
    };
    return { ...data, telemetry };
  } catch {
    return null;
  }
}

export async function runRagBenchmarkApi(
  databaseName = 'Bravo10R2_Demo',
  writeFiles = false
): Promise<{ ok: boolean; report?: RagBenchmarkReport; error?: string }> {
  try {
    const res = await apiFetch('/api/rag/benchmark', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ databaseName, writeFiles }),
      signal: AbortSignal.timeout(60000)
    });
    const data = await res.json();
    if (!res.ok || !data.ok) {
      return { ok: false, error: data.error || `HTTP ${res.status}` };
    }
    return data;
  } catch (err: any) {
    return { ok: false, error: err?.message || 'Lỗi khi chạy Benchmark Vector RAG' };
  }
}

export async function comparePerformance(params: {
  beforeSql: string;
  afterSql: string;
  database?: string;
  runs?: number;
}): Promise<{ ok: true; result: PerfCompareResult } | { ok: false; errorMessage: string }> {
  try {
    const res = await apiFetch('/api/perf/compare', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify(params),
      signal: AbortSignal.timeout(310000)
    });
    const data = await res.json().catch(() => ({}));
    if (!res.ok || !data.ok) {
      return { ok: false, errorMessage: data.errorMessage || data.detail || `Máy chủ trả lỗi HTTP ${res.status}` };
    }
    return { ok: true, result: data as PerfCompareResult };
  } catch (err: any) {
    return { ok: false, errorMessage: err?.name === 'TimeoutError' ? 'Phép đo chạy quá lâu (trên 5 phút).' : (err?.message || 'Không kết nối được máy chủ.') };
  }
}

/* ---------------- Cổng AI (khóa API ở máy chủ) ---------------- */

export async function getAiKeyStatus(): Promise<Record<string, AiKeyStatus> | null> {
  try {
    const res = await apiFetch('/api/ai/keys', { signal: AbortSignal.timeout(5000) });
    if (!res.ok) return null;
    return (await res.json()).providers as Record<string, AiKeyStatus>;
  } catch {
    return null;
  }
}

/** Kiểm tra hạn mức / % token còn lại (không tốn token) và thống kê token theo từng model. */
export async function fetchAiQuota(): Promise<{ ok: true; data: AiQuotaSnapshot } | { ok: false; errorMessage: string }> {
  try {
    const res = await apiFetch('/api/ai/quota', { signal: AbortSignal.timeout(15000) });
    const data = await res.json().catch(() => null);
    if (!res.ok || !data?.ok) {
      return { ok: false, errorMessage: data?.errorMessage || `Máy chủ trả lỗi HTTP ${res.status}` };
    }
    return { ok: true, data: { checkedAt: data.checkedAt, providers: data.providers } };
  } catch (err: any) {
    return { ok: false, errorMessage: err?.name === 'TimeoutError' ? 'Quá thời gian kiểm tra hạn mức.' : 'Không kết nối được máy chủ nội bộ (cổng 5000).' };
  }
}

/** Gửi khóa lên máy chủ (một chiều). Chuỗi rỗng = xóa khóa của nhà cung cấp đó. */
export async function saveAiKeys(provider: AiProvider, keys: string): Promise<{ ok: true; status: AiKeyStatus } | { ok: false; errorMessage: string }> {
  try {
    const res = await apiFetch('/api/ai/keys', {
      method: 'PUT',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ provider, keys }),
      signal: AbortSignal.timeout(8000)
    });
    const data = await res.json().catch(() => ({}));
    if (!res.ok || !data.ok) return { ok: false, errorMessage: data.errorMessage || `Máy chủ trả lỗi HTTP ${res.status}` };
    return { ok: true, status: data.status as AiKeyStatus };
  } catch (err: any) {
    return { ok: false, errorMessage: err?.message || 'Không kết nối được máy chủ.' };
  }
}

export interface AiChatParams {
  provider: AiProvider;
  model: string;
  baseUrl?: string;
  temperature?: number;
  numCtx?: number;
  prompt: string;
  systemPrompt: string;
  history: { role: string; content: string }[];
}

export async function aiChatViaServer(params: AiChatParams): Promise<{ text: string; warning?: string }> {
  let res: Response;
  try {
    res = await apiFetch('/api/ai/chat', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify(params),
      signal: AbortSignal.timeout(240000)
    });
  } catch (err: any) {
    throw new Error(err?.name === 'TimeoutError' ? 'Máy chủ AI phản hồi quá lâu.' : 'Không kết nối được máy chủ nội bộ (cổng 5000). Hãy chạy npm run dev.');
  }
  const data = await res.json().catch(() => ({}));
  if (!res.ok || !data.ok) throw new Error(data.errorMessage || `Máy chủ trả lỗi HTTP ${res.status}`);
  return { text: String(data.text || ''), warning: data.warning };
}

export async function aiTestViaServer(params: { provider: AiProvider; model: string; baseUrl?: string }): Promise<{ success: boolean; message: string; latencyMs?: number }> {
  try {
    const res = await apiFetch('/api/ai/test', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify(params),
      signal: AbortSignal.timeout(90000)
    });
    const data = await res.json().catch(() => null);
    if (!data) return { success: false, message: `Máy chủ trả lỗi HTTP ${res.status}` };
    return data;
  } catch (err: any) {
    return { success: false, message: err?.name === 'TimeoutError' ? 'Quá thời gian chờ.' : 'Không kết nối được máy chủ nội bộ (cổng 5000).' };
  }
}

/** CSDL SQL Server đo được hiệu năng: bỏ các tên trùng với file demo SQLite (những tên đó luôn chạy bằng SQLite). */
export async function listMeasurableDatabases(): Promise<string[]> {
  try {
    const res = await apiFetch('/api/db/databases', { signal: AbortSignal.timeout(8000) });
    if (!res.ok) return [];
    const data = await res.json();
    const fileDbs = new Set<string>((data.localFiles || []).map((f: { name: string }) => String(f.name).toLowerCase()));
    return (data.databases || []).filter((d: string) => !fileDbs.has(d.toLowerCase()));
  } catch {
    return [];
  }
}