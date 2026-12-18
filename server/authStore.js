import { execFile } from 'node:child_process';
import { promisify } from 'node:util';
import { writeFile, unlink } from 'node:fs/promises';
import os from 'node:os';
import path from 'node:path';
import { DatabaseSync } from 'node:sqlite';
import bcrypt from 'bcryptjs';
import { getEngineConfig } from './sqlEngine.js';
import { resolveLocalSqliteDbPath } from './sqliteEngine.js';

const execFileAsync = promisify(execFile);

export const AUTH_TABLE_NAME = 'app_users';
const BCRYPT_ROUNDS = Number(process.env.BCRYPT_ROUNDS || 10);

let activeStore = null; // { mode: 'sqlserver', config } | { mode: 'sqlite', dbPath, dbName }

function toSqlServerNvarcharExpr(value, maxLen = 255) {
  const str = String(value ?? '');
  if (!str) return `CAST(N'' AS NVARCHAR(${maxLen}))`;
  const hex = Buffer.from(str, 'utf16le').toString('hex');
  return `CAST(0x${hex} AS NVARCHAR(${maxLen}))`;
}

async function runAuthSqlCmd(sql, cfg) {
  const tempFile = path.join(os.tmpdir(), `bravo_auth_${process.pid}_${Math.random().toString(36).slice(2)}.sql`);
  const script = `SET NOCOUNT ON;\n${sql}\n`;
  try {
    await writeFile(tempFile, '\uFEFF' + script, 'utf8');
    const args = ['-S', cfg.server, '-d', cfg.database, '-f', '65001', '-s', '\t', '-W', '-C', '-l', '10', '-X1', '-x', '-i', tempFile];
    if (cfg.authMode === 'sql' && cfg.user) {
      args.push('-U', cfg.user, '-P', cfg.password || '');
    } else {
      args.push('-E');
    }
    const { stdout, stderr } = await execFileAsync('sqlcmd', args, {
      encoding: 'utf8',
      timeout: 15000,
      maxBuffer: 2 * 1024 * 1024
    });
    const errMatch = stdout.match(/Msg\s+(\d+),\s+Level\s+(\d+),\s+State\s+\d+[\s\S]*?(?=\r?\n\r?\n|$)/i);
    if (errMatch) {
      throw new Error(errMatch[0].trim());
    }
    if (stderr && stderr.trim()) {
      throw new Error(stderr.trim());
    }
    return stdout;
  } finally {
    await unlink(tempFile).catch(() => {});
  }
}

function parseSqlCmdRows(stdout) {
  const lines = String(stdout || '')
    .split(/\r?\n/)
    .map((l) => l.trimEnd())
    .filter(Boolean);
  if (lines.length < 3) return [];
  const headers = lines[0].split('\t').map((h) => h.trim());
  const rows = [];
  for (const line of lines.slice(2)) {
    if (!line || (/^[-]+(?:\t[-]+)*$/.test(line)) || /^\(\d+\s+rows?\s+affected\)$/i.test(line)) continue;
    const vals = line.split('\t');
    const row = {};
    headers.forEach((h, idx) => {
      const v = vals[idx] !== undefined ? vals[idx].trim() : null;
      row[h] = v === 'NULL' ? null : v;
    });
    rows.push(row);
  }
  return rows;
}

function normalizeUserRow(row, includeHash = false) {
  if (!row) return null;
  const user = {
    id: Number(row.id),
    username: String(row.username || '').trim(),
    role: String(row.role || 'user').trim().toLowerCase() === 'admin' ? 'admin' : 'user',
    status: String(row.status || 'locked').trim().toLowerCase() === 'active' ? 'active' : 'locked',
    createdAt: row.created_at ? String(row.created_at).trim() : undefined
  };
  if (includeHash) {
    user.password_hash = String(row.password_hash || '');
  }
  return user;
}

async function ensureSqlServerSchemaAndSeed(cfg, adminUsername, adminPassword) {
  const createSql = `
IF OBJECT_ID('dbo.app_users', 'U') IS NULL
BEGIN
  CREATE TABLE dbo.app_users (
    id INT IDENTITY(1,1) PRIMARY KEY,
    username NVARCHAR(100) NOT NULL,
    password_hash NVARCHAR(255) NOT NULL,
    role NVARCHAR(20) NOT NULL CONSTRAINT DF_app_users_role DEFAULT N'user',
    status NVARCHAR(20) NOT NULL CONSTRAINT DF_app_users_status DEFAULT N'active',
    created_at DATETIME2 NOT NULL CONSTRAINT DF_app_users_created_at DEFAULT SYSDATETIME(),
    CONSTRAINT UQ_app_users_username UNIQUE (username),
    CONSTRAINT CK_app_users_role CHECK (role IN (N'admin', N'user')),
    CONSTRAINT CK_app_users_status CHECK (status IN (N'active', N'locked'))
  );
END;
`;
  await runAuthSqlCmd(createSql, cfg);

  const checkOut = await runAuthSqlCmd(
    `SELECT TOP 1 id FROM dbo.app_users WHERE LOWER(username) = LOWER(${toSqlServerNvarcharExpr(adminUsername, 100)});`,
    cfg
  );
  const existing = parseSqlCmdRows(checkOut);
  if (existing.length === 0) {
    const hash = await bcrypt.hash(adminPassword, BCRYPT_ROUNDS);
    const insertSql = `
INSERT INTO dbo.app_users (username, password_hash, role, status)
VALUES (
  ${toSqlServerNvarcharExpr(adminUsername, 100)},
  ${toSqlServerNvarcharExpr(hash, 255)},
  N'admin',
  N'active'
);`;
    await runAuthSqlCmd(insertSql, cfg);
    return true;
  }
  return false;
}

async function ensureSqliteSchemaAndSeed(dbPath, adminUsername, adminPassword) {
  const db = new DatabaseSync(dbPath, { open: true });
  try {
    db.exec(`
      CREATE TABLE IF NOT EXISTS app_users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        username TEXT NOT NULL UNIQUE COLLATE NOCASE,
        password_hash TEXT NOT NULL,
        role TEXT NOT NULL DEFAULT 'user' CHECK (role IN ('admin', 'user')),
        status TEXT NOT NULL DEFAULT 'active' CHECK (status IN ('active', 'locked')),
        created_at TEXT NOT NULL DEFAULT (datetime('now', 'localtime'))
      );
    `);

    const existing = db
      .prepare('SELECT id FROM app_users WHERE LOWER(username) = LOWER(?) LIMIT 1')
      .get(adminUsername);
    if (!existing) {
      const hash = await bcrypt.hash(adminPassword, BCRYPT_ROUNDS);
      db.prepare('INSERT INTO app_users (username, password_hash, role, status) VALUES (?, ?, ?, ?)')
        .run(adminUsername, hash, 'admin', 'active');
      return true;
    }
    return false;
  } finally {
    db.close();
  }
}

export async function initAuthStore(baseConfig = {}) {
  const authDbName = process.env.AUTH_DATABASE || baseConfig.database || process.env.SQL_DATABASE || 'Bravo10R2_Demo_SQL';
  const adminUsername = (process.env.ADMIN_INIT_USERNAME || 'admin').trim();
  const adminPassword = process.env.ADMIN_INIT_PASSWORD || 'Admin@123';

  const sqlitePath = resolveLocalSqliteDbPath(authDbName);
  if (sqlitePath) {
    const seeded = await ensureSqliteSchemaAndSeed(sqlitePath, adminUsername, adminPassword);
    activeStore = { mode: 'sqlite', dbPath: sqlitePath, dbName: authDbName };
    return { ...getAuthStoreInfo(), seeded, adminUsername };
  }

  const sqlCfg = getEngineConfig({ ...baseConfig, database: authDbName });
  try {
    await runAuthSqlCmd('SELECT 1 AS ok;', sqlCfg);
    const seeded = await ensureSqlServerSchemaAndSeed(sqlCfg, adminUsername, adminPassword);
    activeStore = { mode: 'sqlserver', config: sqlCfg, dbName: authDbName };
    return { ...getAuthStoreInfo(), seeded, adminUsername };
  } catch (err) {
    const fallbackSqlite = resolveLocalSqliteDbPath('Bravo10R2_Demo');
    if (fallbackSqlite) {
      console.warn(`[BRAVO Auth] Không kết nối được SQL Server [${authDbName}] (${err.message}). Chuyển sang SQLite [Bravo10R2_Demo.db] cho bảng người dùng.`);
      const seeded = await ensureSqliteSchemaAndSeed(fallbackSqlite, adminUsername, adminPassword);
      activeStore = { mode: 'sqlite', dbPath: fallbackSqlite, dbName: 'Bravo10R2_Demo' };
      return { ...getAuthStoreInfo(), seeded, adminUsername };
    }
    throw err;
  }
}

export function getAuthStoreInfo() {
  if (!activeStore) return { mode: 'uninitialized', target: 'none' };
  if (activeStore.mode === 'sqlserver') {
    return {
      mode: 'sqlserver',
      database: activeStore.dbName,
      table: 'dbo.app_users',
      target: `SQL Server [${activeStore.dbName}].dbo.app_users`
    };
  }
  return {
    mode: 'sqlite',
    database: activeStore.dbName,
    table: 'app_users',
    target: `SQLite [${path.basename(activeStore.dbPath)}].app_users`
  };
}

export async function findUserByUsername(username) {
  if (!activeStore) throw new Error('AuthStore chưa được khởi tạo.');
  const clean = String(username || '').trim();
  if (!clean) return null;

  if (activeStore.mode === 'sqlite') {
    const db = new DatabaseSync(activeStore.dbPath, { open: true, readOnly: true });
    try {
      const row = db
        .prepare('SELECT id, username, password_hash, role, status, created_at FROM app_users WHERE LOWER(username) = LOWER(?) LIMIT 1')
        .get(clean);
      return normalizeUserRow(row, true);
    } finally {
      db.close();
    }
  }

  const sql = `
SELECT TOP 1
  id,
  username,
  password_hash,
  role,
  status,
  CONVERT(VARCHAR(30), created_at, 126) AS created_at
FROM dbo.app_users
WHERE LOWER(username) = LOWER(${toSqlServerNvarcharExpr(clean, 100)});`;
  const stdout = await runAuthSqlCmd(sql, activeStore.config);
  const rows = parseSqlCmdRows(stdout);
  return normalizeUserRow(rows[0], true);
}

export async function findUserById(id) {
  if (!activeStore) throw new Error('AuthStore chưa được khởi tạo.');
  const numId = Number(id);
  if (!Number.isInteger(numId) || numId <= 0) return null;

  if (activeStore.mode === 'sqlite') {
    const db = new DatabaseSync(activeStore.dbPath, { open: true, readOnly: true });
    try {
      const row = db
        .prepare('SELECT id, username, role, status, created_at FROM app_users WHERE id = ? LIMIT 1')
        .get(numId);
      return normalizeUserRow(row, false);
    } finally {
      db.close();
    }
  }

  const sql = `
SELECT TOP 1
  id,
  username,
  role,
  status,
  CONVERT(VARCHAR(30), created_at, 126) AS created_at
FROM dbo.app_users
WHERE id = ${numId};`;
  const stdout = await runAuthSqlCmd(sql, activeStore.config);
  const rows = parseSqlCmdRows(stdout);
  return normalizeUserRow(rows[0], false);
}

export async function hashPassword(plain) {
  return bcrypt.hash(String(plain), BCRYPT_ROUNDS);
}

export async function verifyPassword(plain, hash) {
  if (!plain || !hash) return false;
  return bcrypt.compare(String(plain), String(hash));
}
