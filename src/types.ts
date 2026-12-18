export type PanelType = 'chat' | 'history' | 'saved' | 'schema' | 'rules' | 'settings' | null;

export type AuthRole = 'admin' | 'user';
export type AuthStatus = 'active' | 'locked';

export interface AuthUser {
  id: number;
  username: string;
  role: AuthRole;
  status: AuthStatus;
}

export interface KnowledgeRule {
  id: string;
  title: string;
  category: 'core' | 'custom' | 'learned';
  ruleText: string;
  enabled: boolean;
  createdAt: string;
  description?: string;
  exampleGood?: string;
  exampleBad?: string;
}

export type AiProvider = 'claude' | 'openai' | 'gemini' | 'ollama' | 'mock';

export type AgentFlowType = 'generate' | 'optimize' | 'convert' | 'assist';

export type SqlDialect = 'tsql' | 'postgresql';

export type FileWriteMode = 'smart-patch' | 'append' | 'replace-all';

export interface PatchAnalysisResult {
  mode: FileWriteMode;
  foundMatch: boolean;
  matchType: 'routine' | 'query' | 'exact' | 'append' | 'replace-all' | 'marker' | 'line-range' | 'ambiguous' | 'none';
  startLine: number;
  endLine: number;
  totalOriginalLines: number;
  changedLinesCount: number;
  routineName?: string;
  originalBlockPreview?: string;
  newBlockPreview: string;
  description: string;
  updatedContent: string;
}

/** Cấu hình AI phía trình duyệt. Không có khóa API: khóa chỉ nằm ở máy chủ (server/aiGateway.js). */
export interface AiConfig {
  provider: AiProvider;
  /** Chỉ dùng cho Ollama (địa chỉ máy chủ Ollama); các nhà cung cấp khác do máy chủ quyết định. */
  baseUrl: string;
  model: string;
  temperature: number;
  /** Chỉ dùng cho Ollama: số token ngữ cảnh (num_ctx). */
  numCtx?: number;
}

export interface AiKeyStatus {
  configured: boolean;
  count: number;
  /** 4 ký tự cuối của từng khóa, ví dụ "…a1b2". Không bao giờ có khóa đầy đủ. */
  hints: string[];
  source: 'file' | 'env' | 'none';
}

export interface AiRateLimitInfo {
  tokensLimit: number | null;
  tokensRemaining: number | null;
  tokensPct: number | null;
  requestsLimit: number | null;
  requestsRemaining: number | null;
  tokensReset: string | null;
  observedAt: string;
}

export interface AiModelUsage {
  provider: Exclude<AiProvider, 'mock'>;
  model: string;
  reportedModel: string | null;
  requests: number;
  inputTokens: number;
  outputTokens: number;
  totalTokens: number;
  lastRateLimit: AiRateLimitInfo | null;
  updatedAt: string | null;
}

export interface AiKeyQuota {
  index: number;
  hint: string;
  supported: boolean;
  reason?: string;
  unit?: 'quota' | 'usd';
  unlimited?: boolean;
  granted?: number | null;
  used?: number | null;
  remaining?: number | null;
  remainingPct?: number;
  usdGranted?: number | null;
  usdUsed?: number | null;
  usdRemaining?: number | null;
  modelLimitsEnabled?: boolean;
  modelLimits?: { model: string; limit: number | null; allowed: boolean | null }[];
  expiresAt?: string | null;
}

export interface AiProviderQuota {
  provider: Exclude<AiProvider, 'mock'>;
  label: string;
  configured: boolean;
  keyCount: number;
  supported: boolean;
  unlimited: boolean;
  baseUrlHost: string | null;
  reason: string | null;
  keys: AiKeyQuota[];
  models: AiModelUsage[];
}

export interface AiQuotaSnapshot {
  checkedAt: string;
  providers: Record<Exclude<AiProvider, 'mock'>, AiProviderQuota>;
}

export interface AttachedFile {
  name: string;
  content: string;
  sizeBytes?: number;
  handle?: any; // FileSystemFileHandle if supported
}

export interface ColumnSchema {
  name: string;
  type: string;
  isPk?: boolean;
  isFk?: boolean;
  fkRef?: string;
  nullable?: boolean;
  defaultValue?: string;
  checkConstraint?: string;
  description?: string;
}

export type RagEngineType = 'chromadb' | 'faiss';

export interface RagConfig {
  enabled: boolean;
  engine: RagEngineType;
  topK: number;
  expandFk: boolean;
}

export interface RagRetrievedHit {
  tableName: string;
  score: number;
  rank: number;
  reason: 'vector' | 'fk_expansion' | 'fallback' | 'pinned';
  via?: string;
  module?: string;
  columnCount?: number;
  description?: string;
}

export interface RagTelemetry {
  engine: RagEngineType | 'full-schema' | 'client-fallback';
  databaseName: string;
  topK: number;
  expandFk: boolean;
  latencyMs: number;
  totalTablesInDb: number;
  totalColumnsInDb: number;
  retrievedTableCount: number;
  retrievedColumnCount: number;
  tokensFullSchema: number;
  tokensRetrieved: number;
  tokenReductionPct: number;
  retrievedHits: RagRetrievedHit[];
}

export interface TableSchema {
  name: string;
  fullName: string;
  rowCount: number;
  description: string;
  module?: string;
  columns: ColumnSchema[];
}

export interface TableRelationship {
  fromTable: string;
  fromColumn: string;
  toTable: string;
  toColumn: string;
  description: string;
}

export interface SyncResult {
  success: boolean;
  message: string;
  databaseName?: string;
  serverName?: string;
  tableCount?: number;
  totalRows?: number;
  latencyMs?: number;
}

export interface SlashCommand {
  command: string;
  label: string;
  description: string;
  shortcut?: string;
  iconType: 'query' | 'explain' | 'optimize' | 'debug' | 'diff' | 'schema' | 'tonkho' | 'convert' | 'learn';
  flows?: ('generate' | 'optimize')[];
  example: string;
}

export interface ReasoningStep {
  text: string;
  status: 'done' | 'pending' | 'active';
}

export interface QueryResult {
  columns: string[];
  rows: Record<string, any>[];
  rowCount: number;
  executionTimeSec: number;
  status: 'success' | 'error';
  errorMessage?: string;
  /** true: bảng số liệu dựng sẵn của chế độ ngoại tuyến, không phải kết quả chạy thật. */
  sample?: boolean;
  /** true: lệnh đã chạy thử trong giao dịch rồi hoàn tác. */
  dryRun?: boolean;
  notice?: string;
}

/** Kết quả gọi máy chủ: ngoài kết quả thật còn có trường hợp lệnh thay đổi dữ liệu đang chờ xác nhận. */
export interface LiveExecutionOutcome extends QueryResult {
  needsConfirmation?: boolean;
  reasons?: string[];
}

export interface ChatMessage {
  id: string;
  role: 'user' | 'agent';
  timestamp: string;
  content: string;
  commandType?: string;
  flowType?: AgentFlowType;
  reasoningSteps?: ReasoningStep[];
  ragChunkCount?: number;
  ragTelemetry?: RagTelemetry;
  sql?: string;
  sqlTitle?: string;
  result?: QueryResult;
  tips?: string;
  providerUsed?: string;
  isLoading?: boolean;
  attachedFile?: AttachedFile | null;
  sqlDialect?: SqlDialect;
  targetRoutineName?: string;
}

export interface ChatSession {
  id: string;
  title: string;
  createdAt: string;
  lastActive: string;
  messages: ChatMessage[];
  attachedFile?: AttachedFile | null;
}

export interface HistoryItem {
  id: string;
  sql: string;
  timestamp: string;
  status: 'success' | 'error';
  rowCount: number;
  executionTimeSec: number;
}

export interface SavedQuery {
  id: string;
  title: string;
  sql: string;
  createdAt: string;
  category?: string;
}

/* ---------- So sánh hiệu năng hai câu lệnh (câu gốc / câu tối ưu) ---------- */
export interface PerfPlanEntry {
  table: string;
  index: string;
  op: string;
  rows: number;
  estimatedRows: number;
}

export interface PerfPlanSummary {
  scans: PerfPlanEntry[];
  seeks: PerfPlanEntry[];
  missingIndexes: { table: string; impact: number | null; equality: string[]; inequality: string[]; include: string[] }[];
  warnings: { type: string; message: string; expression: string }[];
  operators: number;
  estimatedCost: number | null;
}

export interface PerfSide {
  reads: number;
  cpuMs: number;
  elapsedMs: number;
  wallMs: number;
  byTable: Record<string, { scans: number; reads: number }>;
  rowCount: number;
  columns: string[];
  plan: PerfPlanSummary | null;
  planXml: string;
}

export interface PerfCompareResult {
  ok: true;
  database: string;
  runs: number;
  /** true: cùng tập kết quả; false: khác nhau; null: quá lớn nên chưa đối chiếu được. */
  sameResult: boolean | null;
  before: PerfSide;
  after: PerfSide;
  change: { reads: number | null; cpuMs: number | null; elapsedMs: number | null };
  notes: string[];
  method: string;
}