import { spawn, execFile } from 'node:child_process';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);
const PROJECT_ROOT = path.resolve(__dirname, '..');

const RAG_HOST = process.env.RAG_HOST || '127.0.0.1';
const RAG_PORT = Number(process.env.RAG_PORT || 5001);
const RAG_BASE_URL = `http://${RAG_HOST}:${RAG_PORT}`;

let ragChildProcess = null;
let startPromise = null;
let pythonCache = null;

// Tìm trình thông dịch Python 3 thật: biến PYTHON_EXECUTABLE, rồi "py -3", "python", "python3".
// Trên Windows, "python" có thể là lối tắt Microsoft Store (chạy không ra Python) nên phải thử chạy thật.
async function resolvePython() {
  if (pythonCache) return pythonCache;
  const candidates = [];
  if (process.env.PYTHON_EXECUTABLE) candidates.push({ cmd: process.env.PYTHON_EXECUTABLE, args: [] });
  if (process.platform === 'win32') candidates.push({ cmd: 'py', args: ['-3'] });
  candidates.push({ cmd: 'python', args: [] }, { cmd: 'python3', args: [] });
  for (const c of candidates) {
    const ok = await new Promise((resolve) => {
      execFile(c.cmd, [...c.args, '-c', 'import sys; print(sys.version_info[0])'], { timeout: 8000, windowsHide: true }, (err, stdout) =>
        resolve(!err && String(stdout).trim() === '3')
      );
    });
    if (ok) {
      pythonCache = c;
      return c;
    }
  }
  return null;
}

async function fetchRagJson(route, options = {}, timeoutMs = 15000) {
  const controller = new AbortController();
  const timer = setTimeout(() => controller.abort(), timeoutMs);
  try {
    const resp = await fetch(`${RAG_BASE_URL}${route}`, {
      ...options,
      signal: controller.signal,
      headers: {
        'Content-Type': 'application/json',
        ...(options.headers || {}),
      },
    });
    const text = await resp.text();
    let data = {};
    try {
      data = text ? JSON.parse(text) : {};
    } catch {
      data = { detail: text };
    }
    if (!resp.ok) {
      throw new Error(data.detail || data.error || `RAG Service HTTP ${resp.status}`);
    }
    return data;
  } finally {
    clearTimeout(timer);
  }
}

export async function pingRagService() {
  try {
    return await fetchRagJson('/health', { method: 'GET' }, 1500);
  } catch {
    return null;
  }
}

export async function ensureRagServiceStarted() {
  const existing = await pingRagService();
  if (existing?.ok) return existing;

  if (startPromise) return startPromise;

  startPromise = (async () => {
    const py = await resolvePython();
    if (!py) {
      throw new Error(
        'Không tìm thấy Python 3 (lệnh "python" có thể chỉ là lối tắt Microsoft Store). Cài Python 3 hoặc đặt biến PYTHON_EXECUTABLE.'
      );
    }
    const scriptPath = path.join(PROJECT_ROOT, 'rag_service', 'server.py');

    const child = spawn(py.cmd, [...py.args, scriptPath], {
      cwd: PROJECT_ROOT,
      stdio: ['ignore', 'pipe', 'pipe'],
      windowsHide: true,
      env: {
        ...process.env,
        RAG_HOST,
        RAG_PORT: String(RAG_PORT),
        PYTHONUTF8: '1',
        ANONYMIZED_TELEMETRY: 'False',
      },
    });

    ragChildProcess = child;
    child.stdout?.on('data', (chunk) => {
      const msg = String(chunk).trim();
      if (msg) console.log(msg);
    });
    child.stderr?.on('data', (chunk) => {
      const msg = String(chunk).trim();
      if (msg) console.error(`[RAG stderr] ${msg}`);
    });
    child.on('exit', () => {
      if (ragChildProcess === child) {
        ragChildProcess = null;
      }
    });

    const cleanup = () => {
      if (ragChildProcess && !ragChildProcess.killed) {
        try {
          ragChildProcess.kill();
        } catch {
          // Ignore cleanup errors
        }
      }
    };
    process.once('exit', cleanup);

    // Lần chạy đầu, dịch vụ phải nạp ChromaDB/FAISS và dựng chỉ mục lược đồ nên có thể mất hơn 10 giây (máy chậm: lâu hơn).
    // Chờ tối đa 120 giây; nếu tiến trình Python đã thoát thì báo ngay thay vì chờ hết thời gian.
    for (let attempt = 0; attempt < 480; attempt++) {
      const health = await pingRagService();
      if (health?.ok) {
        return health;
      }
      if (child.exitCode !== null || child.signalCode !== null) {
        throw new Error(
          'Dịch vụ Python RAG đã thoát ngay khi khởi động (xem dòng [RAG stderr] ở trên). Thường do thiếu thư viện: chạy "pip install -r rag_service/requirements.txt".'
        );
      }
      await new Promise((r) => setTimeout(r, 250));
    }
    throw new Error('Không thể khởi động Python Vector RAG Service (ChromaDB/FAISS) trên cổng 5001.');
  })();

  try {
    return await startPromise;
  } finally {
    startPromise = null;
  }
}

export async function getRagHealth() {
  try {
    return await ensureRagServiceStarted();
  } catch (err) {
    return {
      ok: false,
      error: err instanceof Error ? err.message : String(err),
      indexedDatabases: [],
    };
  }
}

export async function getRagStats(databaseName) {
  await ensureRagServiceStarted();
  const qs = databaseName ? `?databaseName=${encodeURIComponent(databaseName)}` : '';
  return fetchRagJson(`/stats${qs}`, { method: 'GET' }, 5000);
}

export async function indexSchemaInRag({ databaseName, tables, relationships = [] }) {
  await ensureRagServiceStarted();
  return fetchRagJson(
    '/index',
    {
      method: 'POST',
      body: JSON.stringify({ databaseName, tables, relationships }),
    },
    30000
  );
}

export async function searchSchemaInRag({
  databaseName,
  query,
  engine = 'chromadb',
  topK = 8,
  expandFk = true,
  maxExpandedTables,
}) {
  await ensureRagServiceStarted();
  return fetchRagJson(
    '/search',
    {
      method: 'POST',
      body: JSON.stringify({
        databaseName,
        query,
        engine,
        topK,
        expandFk,
        ...(maxExpandedTables ? { maxExpandedTables } : {}),
      }),
    },
    10000
  );
}

export async function comparePerformanceInService({ beforeSql, afterSql, runs, connection }) {
  await ensureRagServiceStarted();
  // Tối đa 31 lượt x 2 câu x 60 s mỗi lượt là quá dài; đặt trần 5 phút cho cả phép đo.
  return fetchRagJson(
    '/perf/compare',
    { method: 'POST', body: JSON.stringify({ beforeSql, afterSql, runs, connection }) },
    300000
  );
}

export async function runRagBenchmarkInService({ databaseName = 'Bravo10R2_Demo', writeFiles = false } = {}) {
  await ensureRagServiceStarted();
  return fetchRagJson(
    '/benchmark',
    {
      method: 'POST',
      body: JSON.stringify({ databaseName, writeFiles }),
    },
    60000
  );
}
