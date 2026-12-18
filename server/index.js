import express from 'express';
import cors from 'cors';
import { testConnection, listDatabases, executeQuery, getEngineConfig, EXECUTION_MODES } from './sqlEngine.js';
import { checkSql } from './sqlCheck.js';
import { fetchLiveSchema, invalidateSchemaCache } from './schemaService.js';
import { validateQuerySafety } from './queryGuard.js';
import { AiGatewayError, aiChat, aiTest, getAiQuota, keyStatus, setKeys } from './aiGateway.js';
import { listLocalSqliteDatabases, resolveLocalSqliteDbPath } from './sqliteEngine.js';
import {
  ensureRagServiceStarted,
  getRagHealth,
  getRagStats,
  indexSchemaInRag,
  searchSchemaInRag,
  runRagBenchmarkInService,
  comparePerformanceInService
} from './ragBridge.js';
import { initAuthStore, getAuthStoreInfo } from './authStore.js';
import {
  handleLogin,
  handleLogout,
  handleMe,
  requireAuth,
  requireAdmin
} from './authService.js';

const app = express();
// Không dùng biến PORT chung: nhiều công cụ tự đặt PORT, trong khi proxy của Vite luôn trỏ tới cổng này.
const PORT = Number(process.env.BACKEND_PORT || 5000);

const defaultDatabase = process.env.SQL_DATABASE || 'Bravo10R2_Demo_SQL';

// Máy chủ chỉ phục vụ giao diện chạy trên chính máy này (Vite, cổng 5173).
const HOST = process.env.HOST || '127.0.0.1';
const ALLOWED_ORIGINS = new Set(
  (process.env.ALLOWED_ORIGINS || 'http://localhost:5173,http://127.0.0.1:5173')
    .split(',')
    .map((s) => s.trim())
    .filter(Boolean)
);

app.use(cors({
  origin: (origin, cb) => cb(null, !origin || ALLOWED_ORIGINS.has(origin)),
  credentials: true
}));
// Trang web khác đang mở trong trình duyệt không được gọi API (chống CSRF/DNS rebinding):
// có tiêu đề Origin mà không nằm trong danh sách cho phép thì từ chối.
app.use((req, res, next) => {
  const origin = req.headers.origin;
  if (origin && !ALLOWED_ORIGINS.has(origin)) {
    return res.status(403).json({ status: 'error', errorMessage: `Nguồn ${origin} không được phép gọi API.` });
  }
  next();
});
app.use(express.json({ limit: '25mb' }));

// Active connection state in memory
let currentConfig = getEngineConfig({
  server: process.env.SQL_SERVER || 'localhost',
  database: defaultDatabase,
  authMode: process.env.SQL_AUTH_MODE || 'windows',
  user: process.env.SQL_USER || '',
  password: process.env.SQL_PASSWORD || ''
});

// Health check (công khai)
app.get('/api/health', (req, res) => {
  res.json({
    status: 'ok',
    service: 'BRAVO SQL Agent Backend Server',
    port: PORT,
    database: currentConfig.database,
    server: currentConfig.server
  });
});

// ==================== XÁC THỰC & PHIÊN ĐĂNG NHẬP ====================
app.post('/api/auth/login', handleLogin);
app.post('/api/auth/logout', handleLogout);
app.get('/api/auth/me', handleMe);

// Test connection
app.get('/api/db/status', requireAuth, async (req, res) => {
  const result = await testConnection(currentConfig);
  res.json({
    ...result,
    activeConfig: {
      server: currentConfig.server,
      database: currentConfig.database,
      authMode: currentConfig.authMode
    }
  });
});

// List available databases (File DBs in database/ + SQL Server instances)
app.get('/api/db/databases', requireAuth, async (req, res) => {
  const databases = await listDatabases(currentConfig);
  const localFiles = listLocalSqliteDatabases();
  res.json({ databases, localFiles });
});

// Switch active database or update connection (chỉ admin)
app.post('/api/db/config', requireAdmin, async (req, res) => {
  const { server, database, authMode, user, password } = req.body;
  if (server) currentConfig.server = server;
  if (database && database !== currentConfig.database) {
    currentConfig.database = database;
    invalidateSchemaCache();
  }
  if (authMode) currentConfig.authMode = authMode;
  if (user !== undefined) currentConfig.user = user;
  if (password !== undefined) currentConfig.password = password;

  const test = await testConnection(currentConfig);
  res.json({
    success: test.success,
    message: test.message,
    activeConfig: {
      server: currentConfig.server,
      database: currentConfig.database,
      authMode: currentConfig.authMode
    }
  });
});

// Fetch live schema directly from SQLite File DB or SQL Server (auto-index into Vector RAG only if needed)
app.get('/api/db/schema', requireAuth, async (req, res) => {
  try {
    const forceRefresh = req.query.refresh === '1' || req.query.refresh === 'true';
    const schema = await fetchLiveSchema(currentConfig, forceRefresh);
    if (schema?.tables?.length) {
      const targetDb = schema.databaseName || currentConfig.database;
      getRagStats(targetDb)
        .then((stats) => {
          const columnCount = schema.tables.reduce((n, t) => n + (t.columns?.length || 0), 0);
          if (stats?.database?.tableCount === schema.tables.length
            && stats.database.columnCount === columnCount
            && stats.database.relationshipCount === (schema.relationships || []).length) {
            return null;
          }
          return indexSchemaInRag({
            databaseName: targetDb,
            tables: schema.tables,
            relationships: schema.relationships || []
          });
        })
        .catch(() => {
          // Non-fatal: rag_service may still be booting
        });
    }
    res.json(schema);
  } catch (err) {
    res.status(500).json({
      error: err.message,
      databaseName: currentConfig.database
    });
  }
});

// ==================== VECTOR RAG (ChromaDB / FAISS) APIs ====================

app.get('/api/rag/health', requireAuth, async (req, res) => {
  const health = await getRagHealth();
  res.status(health.ok ? 200 : 503).json(health);
});

app.get('/api/rag/stats', requireAuth, async (req, res) => {
  try {
    const databaseName = req.query.databaseName ? String(req.query.databaseName) : undefined;
    const stats = await getRagStats(databaseName);
    res.json(stats);
  } catch (err) {
    res.status(500).json({ ok: false, error: err.message });
  }
});

app.post('/api/rag/index', requireAdmin, async (req, res) => {
  try {
    let { databaseName, tables, relationships } = req.body || {};
    const targetDb = databaseName || currentConfig.database;
    const isFileDb = Boolean(resolveLocalSqliteDbPath(targetDb));
    if (isFileDb || !Array.isArray(tables) || tables.length === 0) {
      const schema = await fetchLiveSchema({ ...currentConfig, database: targetDb }, false);
      databaseName = schema.databaseName || targetDb;
      tables = schema.tables;
      relationships = schema.relationships || [];
    }
    const result = await indexSchemaInRag({ databaseName, tables, relationships });
    res.json(result);
  } catch (err) {
    res.status(500).json({ ok: false, error: err.message });
  }
});

app.post('/api/rag/search', requireAuth, async (req, res) => {
  try {
    const { databaseName, query, engine, topK, expandFk, maxExpandedTables } = req.body || {};
    if (!query || !String(query).trim()) {
      return res.status(400).json({ ok: false, error: 'query không được để trống.' });
    }
    const result = await searchSchemaInRag({
      databaseName: databaseName || currentConfig.database,
      query: String(query),
      engine: engine || 'chromadb',
      topK: topK || 8,
      expandFk: expandFk !== false,
      maxExpandedTables
    });
    res.json(result);
  } catch (err) {
    res.status(err.message?.includes('not indexed') ? 404 : 500).json({
      ok: false,
      error: err.message
    });
  }
});

app.post('/api/rag/benchmark', requireAdmin, async (req, res) => {
  try {
    const { databaseName, writeFiles } = req.body || {};
    const result = await runRagBenchmarkInService({
      databaseName: databaseName || 'Bravo10R2_Demo_SQL',
      writeFiles: Boolean(writeFiles)
    });
    res.json(result);
  } catch (err) {
    res.status(500).json({ ok: false, error: err.message });
  }
});

// ---------------- Cổng AI: khóa API chỉ nằm ở máy chủ ----------------
// Khóa chỉ đi một chiều (giao diện -> máy chủ). Không có API nào trả khóa về, chỉ trả số lượng và 4 ký tự cuối.
const aiFail = (res, err) => {
  const status = err instanceof AiGatewayError ? err.status : 500;
  res.status(status).json({ ok: false, code: err.code || 'AI_ERROR', errorMessage: err.message });
};

app.get('/api/ai/keys', requireAuth, (req, res) => {
  res.json({ ok: true, providers: keyStatus() });
});

app.put('/api/ai/keys', requireAdmin, (req, res) => {
  try {
    const { provider, keys } = req.body || {};
    if (typeof provider !== 'string' || (keys !== undefined && typeof keys !== 'string')) {
      throw new AiGatewayError(400, 'Yêu cầu không hợp lệ.', 'BAD_REQUEST');
    }
    res.json({ ok: true, status: setKeys(provider, keys || '') });
  } catch (err) {
    aiFail(res, err);
  }
});

app.post('/api/ai/chat', requireAuth, async (req, res) => {
  try {
    const result = await aiChat(req.body);
    res.json({ ok: true, ...result });
  } catch (err) {
    aiFail(res, err);
  }
});

app.post('/api/ai/test', requireAuth, async (req, res) => {
  res.json(await aiTest(req.body));
});

app.get('/api/ai/quota', requireAuth, async (req, res) => {
  try {
    res.json({ ok: true, ...(await getAiQuota()) });
  } catch (err) {
    aiFail(res, err);
  }
});

// Execute arbitrary SQL query on SQL Server
app.post('/api/db/execute', requireAuth, async (req, res) => {
  const { sql, database, mode } = req.body;
  if (!sql || typeof sql !== 'string' || !sql.trim()) {
    return res.status(400).json({
      status: 'error',
      errorMessage: 'Câu lệnh SQL không được để trống.'
    });
  }
  if (mode !== undefined && !EXECUTION_MODES.includes(mode)) {
    return res.status(400).json({
      status: 'error',
      errorMessage: `Chế độ thực thi không hợp lệ: ${mode}. Chỉ nhận ${EXECUTION_MODES.join(', ')}.`
    });
  }
  if (mode === 'commit' && req.user?.role !== 'admin') {
    return res.status(403).json({
      status: 'error',
      code: 'FORBIDDEN',
      errorMessage: 'Chỉ quản trị viên (admin) mới được phép chạy thật lệnh ghi/thay đổi dữ liệu (commit). Bạn vẫn có thể chạy thử (dry-run).'
    });
  }

  const runConfig = database ? { ...currentConfig, database } : currentConfig;
  // Mặc định 'auto': lệnh thay đổi dữ liệu/cấu trúc không tự chạy mà trả 'needs-confirmation'.
  const result = await executeQuery(sql, runConfig, { mode });
  res.json(result);
});

// Kiểm tra câu lệnh với CSDL mà không thực thi (dùng để tự sửa câu lệnh do mô hình sinh trước khi hiển thị).
app.post('/api/db/check', requireAuth, async (req, res) => {
  const { sql, database } = req.body || {};
  if (typeof sql !== 'string' || !sql.trim()) return res.status(400).json({ ok: false, checked: false, errorMessage: 'Thiếu câu lệnh.' });
  try {
    res.json(await checkSql(sql, database ? { ...currentConfig, database } : currentConfig));
  } catch (err) {
    res.json({ ok: true, checked: false, reason: err.message });
  }
});
// So sánh hiệu năng hai câu lệnh (câu gốc / câu tối ưu) trên SQL Server: STATISTICS IO/TIME + kế hoạch thực thi.
// Chỉ nhận lệnh đọc; dịch vụ Python chạy mỗi lượt trong giao dịch luôn hoàn tác và kiểm tra lại lần nữa.
app.post('/api/perf/compare', requireAuth, async (req, res) => {
  const { beforeSql, afterSql, database, runs } = req.body || {};
  const fail = (code, msg) => res.status(code).json({ ok: false, errorMessage: msg });

  for (const [label, sql] of [['câu gốc', beforeSql], ['câu đã tối ưu', afterSql]]) {
    if (typeof sql !== 'string' || !sql.trim()) return fail(400, `Thiếu ${label}.`);
    const safety = validateQuerySafety(sql);
    if (!safety.safe) return fail(400, `${label[0].toUpperCase()}${label.slice(1)} bị từ chối: ${safety.reasons.join('; ')}`);
    if (safety.risk === 'modify') {
      return fail(400, `Chỉ so sánh lệnh đọc. ${label[0].toUpperCase()}${label.slice(1)} có lệnh thay đổi dữ liệu hoặc cấu trúc.`);
    }
  }

  const targetDb = database || currentConfig.database;
  if (resolveLocalSqliteDbPath(targetDb)) {
    return fail(400, `[${targetDb}] là file demo SQLite, không có kế hoạch thực thi để so sánh. Hãy chọn một CSDL SQL Server (ví dụ Bravo10R2_Demo_SQL).`);
  }

  try {
    const result = await comparePerformanceInService({
      beforeSql,
      afterSql,
      runs: Number.isFinite(Number(runs)) ? Number(runs) : undefined,
      connection: {
        server: currentConfig.server,
        database: targetDb,
        authMode: currentConfig.authMode,
        user: currentConfig.user || '',
        password: currentConfig.password || ''
      }
    });
    res.json(result);
  } catch (err) {
    const message = err instanceof Error ? err.message : String(err);
    res.status(/HTTP 429|đang có một phép/i.test(message) ? 429 : 500).json({ ok: false, errorMessage: message });
  }
});

async function startServer() {
  try {
    const authInit = await initAuthStore(currentConfig);
    console.log(
      `[BRAVO Auth] Store: ${authInit.target}` +
      (authInit.seeded ? ` (Đã seed admin ban đầu: "${authInit.adminUsername}")` : '')
    );
  } catch (err) {
    console.error(`[BRAVO Auth] Lỗi khởi tạo bảng người dùng: ${err.message}`);
    process.exit(1);
  }

  app.listen(PORT, HOST, () => {
    const storeInfo = getAuthStoreInfo();
    console.log(`[BRAVO SQL Backend] Server running at http://${HOST}:${PORT} (chỉ nhận kết nối từ chính máy này)`);
    console.log(`[BRAVO SQL Backend] Target DB: [${currentConfig.database}] (${resolveLocalSqliteDbPath(currentConfig.database) ? 'Local SQLite File DB' : currentConfig.server}) | Auth: ${storeInfo.target}`);
    ensureRagServiceStarted()
      .then((h) => {
        const dbs = (h.indexedDatabases || []).map((d) => `${d.databaseName}(${d.tableCount})`).join(', ');
        console.log(`[BRAVO SQL Backend] Vector RAG Ready (ChromaDB v${h.chromadbVersion} / FAISS v${h.faissVersion}) | Indexed: ${dbs || 'none'}`);
      })
      .catch((err) => {
        console.warn(`[BRAVO SQL Backend] Vector RAG background startup warning: ${err.message}`);
      });
  });
}

startServer();
