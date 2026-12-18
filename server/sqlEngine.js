import { execFile } from 'child_process';
import { promisify } from 'util';
import { writeFile, unlink } from 'node:fs/promises';
import os from 'node:os';
import path from 'node:path';
import { validateQuerySafety, stripNoise } from './queryGuard.js';
import {
  listLocalSqliteDatabases,
  resolveLocalSqliteDbPath,
  executeSqliteQuery
} from './sqliteEngine.js';

const execFileAsync = promisify(execFile);

const DEFAULT_CONFIG = {
  server: 'localhost',
  database: 'Bravo10R2_Demo_SQL',
  authMode: 'windows',
  user: '',
  password: '',
  timeoutMs: 30000
};

export function getEngineConfig(custom = {}) {
  return {
    ...DEFAULT_CONFIG,
    ...custom
  };
}

function buildSqlCmdArgs(sql, config = {}, inputFile = null) {
  const cfg = getEngineConfig(config);
  const args = ['-S', cfg.server, '-d', cfg.database, '-f', '65001', '-s', '\t', '-W', '-C', '-l', '10'];

  if (cfg.authMode === 'sql' && cfg.user) {
    args.push('-U', cfg.user, '-P', cfg.password || '');
  } else {
    args.push('-E'); // Windows Authentication
  }

  if (inputFile) {
    args.push('-X1', '-x', '-i', inputFile);
  } else {
    const wrappedSql = /^\s*SET\s+NOCOUNT\b/i.test(sql) ? sql : `SET NOCOUNT ON;\n${sql}`;
    args.push('-Q', wrappedSql);
  }

  return args;
}

export async function testConnection(config = {}) {
  const startTime = Date.now();
  const sqlitePath = resolveLocalSqliteDbPath(config.database);
  if (sqlitePath) {
    const localDbs = listLocalSqliteDatabases();
    const matched = localDbs.find((d) => d.name.toLowerCase() === String(config.database).toLowerCase());
    return {
      success: true,
      serverName: 'Local File DB (database/)',
      currentDb: matched?.name || config.database,
      engine: 'sqlite_file',
      tableCount: matched?.tableCount || 0,
      latencyMs: Math.max(1, Date.now() - startTime),
      message: `Kết nối thành công tới File DB [${matched?.name || config.database}] (${matched?.tableCount || 0} bảng)`
    };
  }

  try {
    const args = buildSqlCmdArgs('SELECT @@SERVERNAME AS ServerName, DB_NAME() AS CurrentDb, @@VERSION AS SqlVersion;', config);
    const { stdout } = await execFileAsync('sqlcmd', args, {
      encoding: 'utf8',
      timeout: 10000
    });

    const elapsed = Date.now() - startTime;
    const lines = stdout.split(/\r?\n/).map(l => l.trim()).filter(Boolean);

    let serverName = config.server || 'localhost';
    let currentDb = config.database || 'Bravo10R2_Demo_SQL';

    if (lines.length >= 3) {
      const vals = lines[2].split('\t');
      serverName = vals[0] || serverName;
      currentDb = vals[1] || currentDb;
    }

    return {
      success: true,
      serverName,
      currentDb,
      latencyMs: elapsed,
      message: `Kết nối thành công tới SQL Server (${serverName}) database [${currentDb}]`
    };
  } catch (err) {
    return {
      success: false,
      message: err.message || 'Không thể kết nối tới SQL Server',
      error: err.message
    };
  }
}

export async function listDatabases(config = {}) {
  const localNames = listLocalSqliteDatabases().map((d) => d.name);
  let sqlDbs = ['Bravo10R2_Demo_SQL'];
  try {
    const sql = `SELECT name FROM sys.databases WHERE state = 0 AND name NOT IN ('master', 'tempdb', 'model', 'msdb') ORDER BY name;`;
    const args = buildSqlCmdArgs(sql, { ...config, database: 'master' });
    const { stdout } = await execFileAsync('sqlcmd', args, { encoding: 'utf8', timeout: 4000 });

    const lines = stdout.split(/\r?\n/).map(l => l.trim()).filter(Boolean);
    if (lines.length >= 3) {
      const parsed = lines.slice(2).filter(d => !d.startsWith('---') && !d.includes('rows affected'));
      if (parsed.length > 0) sqlDbs = parsed;
    }
  } catch {
    // Keep SQL Server fallback list when local sqlcmd is offline
  }
  const merged = [...localNames];
  for (const name of sqlDbs) {
    if (!merged.some((m) => m.toLowerCase() === name.toLowerCase())) {
      merged.push(name);
    }
  }
  return merged;
}

/**
 * Chế độ thực thi (options.mode):
 *  - 'auto'    (mặc định): chỉ chạy lệnh chỉ đọc hoặc chỉ ghi bảng tạm; lệnh thay đổi dữ liệu/cấu trúc
 *              không được chạy mà trả `status: 'needs-confirmation'`.
 *  - 'dry-run': chạy lệnh thay đổi trong một giao dịch rồi ROLLBACK, không lưu gì.
 *  - 'commit' : chạy thật và lưu; chỉ dùng sau khi người dùng đã xác nhận rõ ràng.
 * File SQLite luôn chỉ đọc nên không bao giờ nhận lệnh thay đổi.
 */
export const EXECUTION_MODES = ['auto', 'dry-run', 'commit'];

export async function executeQuery(rawSql, config = {}, options = {}) {
  if (resolveLocalSqliteDbPath(config.database)) {
    return executeSqliteQuery(rawSql, config);
  }
  const mode = EXECUTION_MODES.includes(options.mode) ? options.mode : 'auto';
  const safety = validateQuerySafety(rawSql);
  if (!safety.safe) {
    return {
      status: 'error',
      errorMessage: safety.error,
      columns: [],
      rows: [],
      rowCount: 0,
      executionTimeSec: 0
    };
  }

  let sqlToRun = rawSql;
  let dryRun = false;
  if (safety.risk === 'modify') {
    if (mode === 'auto') {
      return {
        status: 'needs-confirmation',
        risk: 'modify',
        reasons: safety.reasons,
        errorMessage: `Chưa chạy: câu lệnh làm thay đổi dữ liệu hoặc cấu trúc (${safety.reasons.join('; ')}). Cần người dùng xác nhận.`,
        columns: [],
        rows: [],
        rowCount: 0,
        executionTimeSec: 0
      };
    }
    if (mode === 'dry-run') {
      // CREATE PROCEDURE/VIEW/FUNCTION/TRIGGER phải đứng đầu lô và GO không phải lệnh T-SQL: không bọc được trong giao dịch.
      if (/^\s*GO\s*$/im.test(rawSql) || /\bCREATE\s+(?:OR\s+ALTER\s+)?(?:PROC(?:EDURE)?|VIEW|FUNCTION|TRIGGER|SCHEMA)\b/i.test(stripNoise(rawSql))) {
        return {
          status: 'error',
          errorMessage: 'Không thể chạy thử rồi hoàn tác với script có GO hoặc CREATE PROCEDURE/VIEW/FUNCTION/TRIGGER. Hãy chạy thật hoặc hủy.',
          columns: [],
          rows: [],
          rowCount: 0,
          executionTimeSec: 0
        };
      }
      sqlToRun = `SET NOCOUNT OFF;\nSET XACT_ABORT ON;\nBEGIN TRANSACTION;\n${rawSql}\n;\nROLLBACK TRANSACTION;`;
      dryRun = true;
    }
  }

  const result = await runSqlCmd(sqlToRun, config, safety);
  if (dryRun && result.status === 'success') {
    return {
      ...result,
      dryRun: true,
      notice: 'Đã chạy thử trong giao dịch rồi hoàn tác (ROLLBACK): dữ liệu không bị thay đổi.'
    };
  }
  return result;
}

async function runSqlCmd(sqlToRun, config, safety) {
  const startTime = process.hrtime();
  const cfg = getEngineConfig(config);
  const wrappedSql = /^\s*SET\s+NOCOUNT\b/i.test(sqlToRun) ? sqlToRun : `SET NOCOUNT ON;\n${sqlToRun}`;
  const tempFile = path.join(os.tmpdir(), `bravo_exec_${process.pid}_${Math.random().toString(36).slice(2)}.sql`);

  try {
    // Ghi ra tệp tạm (-i) thay vì nhồi SQL nhiều dòng vào -Q để tránh giới hạn/lỗi thoát ký tự dòng lệnh Windows
    await writeFile(tempFile, '\uFEFF' + wrappedSql, 'utf8');
    const args = buildSqlCmdArgs(wrappedSql, cfg, tempFile);
    const { stdout, stderr } = await execFileAsync('sqlcmd', args, {
      encoding: 'utf8',
      timeout: cfg.timeoutMs || 30000,
      maxBuffer: 50 * 1024 * 1024
    });

    const elapsedParts = process.hrtime(startTime);
    const executionTimeSec = Number((elapsedParts[0] + elapsedParts[1] / 1e9).toFixed(3));

    // Check for SQL errors in output
    const errMatch = stdout.match(/Msg\s+(\d+),\s+Level\s+(\d+),\s+State\s+\d+[\s\S]*?(?=\r?\n\r?\n|$)/i);
    if (errMatch) {
      return {
        status: 'error',
        errorMessage: errMatch[0].trim(),
        columns: [],
        rows: [],
        rowCount: 0,
        executionTimeSec
      };
    }

    if (stderr && stderr.trim()) {
      return {
        status: 'error',
        errorMessage: stderr.trim(),
        columns: [],
        rows: [],
        rowCount: 0,
        executionTimeSec
      };
    }

    const lines = stdout.split(/\r?\n/).map(l => l.trimEnd()).filter(Boolean);

    // If no output or empty result
    if (lines.length === 0) {
      return {
        status: 'success',
        columns: ['Ket_Qua'],
        rows: [{ Ket_Qua: 'Lệnh đã thực thi thành công (0 dòng trả về)' }],
        rowCount: 0,
        executionTimeSec
      };
    }

    // Header line and separator
    const headerLine = lines[0];
    const columns = headerLine.split('\t').map(c => c.trim()).filter(Boolean);

    if (columns.length === 0 || lines.length === 1) {
      return {
        status: 'success',
        columns: ['Thong_Bao'],
        rows: [{ Thong_Bao: stdout.trim() || 'Thực thi thành công.' }],
        rowCount: 0,
        executionTimeSec
      };
    }

    // Data rows (skip line 1 which is separator dashes '-----')
    const dataLines = lines.slice(2);
    const rows = [];

    for (const line of dataLines) {
      if (!line || line.startsWith('(') && line.includes('affected')) continue;
      const values = line.split('\t');
      const row = {};
      columns.forEach((col, idx) => {
        let val = values[idx] !== undefined ? values[idx].trim() : null;
        if (val === 'NULL') val = null;
        else if (val && !isNaN(val) && !val.startsWith('0') && val.length < 15) {
          const num = Number(val);
          if (!isNaN(num)) val = num;
        }
        row[col] = val;
      });
      rows.push(row);
    }

    return {
      status: 'success',
      columns,
      rows,
      rowCount: rows.length,
      executionTimeSec,
      isReadOnly: safety.isReadOnly
    };
  } catch (err) {
    const elapsedParts = process.hrtime(startTime);
    const executionTimeSec = Number((elapsedParts[0] + elapsedParts[1] / 1e9).toFixed(3));
    const combined = [err.stdout, err.stderr].filter(Boolean).join('\n').trim();
    const sqlMsgMatch = combined.match(/Msg\s+\d+,\s+Level\s+\d+,\s+State\s+\d+[\s\S]*?(?=\r?\n\r?\n|$)/i);
    const sqlcmdErrLines = combined
      .split(/\r?\n/)
      .filter(l => /Sqlcmd:\s*Error:/i.test(l))
      .join('\n')
      .trim();

    let errorMessage;
    if (sqlMsgMatch) {
      errorMessage = sqlMsgMatch[0].trim();
    } else if (err.killed || err.signal === 'SIGTERM' || err.code === 'ETIMEDOUT') {
      const sec = Math.round((cfg.timeoutMs || 30000) / 1000);
      errorMessage = `Quá thời gian chờ (${sec}s) khi chạy câu lệnh trên SQL Server (${cfg.server}). ${sqlcmdErrLines || 'Kiểm tra tài nguyên RAM hoặc thử tắt bớt instance SQL không dùng.'}`.trim();
    } else if (sqlcmdErrLines) {
      errorMessage = sqlcmdErrLines;
    } else {
      errorMessage = combined || err.message || 'Lỗi khi thực thi câu lệnh trên SQL Server';
    }

    return {
      status: 'error',
      errorMessage,
      columns: [],
      rows: [],
      rowCount: 0,
      executionTimeSec
    };
  } finally {
    await unlink(tempFile).catch(() => {});
  }
}
