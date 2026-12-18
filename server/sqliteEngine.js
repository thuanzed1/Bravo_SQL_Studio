import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { DatabaseSync } from 'node:sqlite';
import { validateQuerySafety } from './queryGuard.js';

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);
const PROJECT_ROOT = path.resolve(__dirname, '..');
const DATABASE_DIR = path.join(PROJECT_ROOT, 'database');

function inferModuleFromName(tableName, desc = '') {
  const low = String(tableName).toLowerCase();
  const dLow = String(desc).toLowerCase();
  if (dLow.includes('[hệ thống]') || low.startsWith('b00')) return 'Hệ thống & Từ điển';
  if (low.includes('stationery')) return 'Hành chính - Văn phòng phẩm';
  if (low.startsWith('b30hrm') || low.includes('hrm') || low === 'b20employee' || low === 'b20dept') {
    return 'Nhân sự - Tiền lương (HRM)';
  }
  if (low.includes('duedocsales') || low.includes('accdocsales') || (low.includes('bizdoc') && low.includes('so'))) {
    return 'Bán hàng & Công nợ phải thu';
  }
  if (low.includes('duedocpurchase') || low.includes('accdocpurchase') || (low.includes('bizdoc') && low.includes('po'))) {
    return 'Mua hàng & Công nợ phải trả';
  }
  if (
    low.includes('stock') ||
    low.includes('inventory') ||
    low.includes('accdocitem') ||
    ['b20warehouse', 'b20item', 'b20itemgroup', 'b20itemcatg', 'b20bom', 'b20bomdetail', 'b30statsdoc', 'b30statsdocdetail'].includes(low)
  ) {
    return 'Kho & Sản xuất';
  }
  if (
    low.includes('generalledger') ||
    low.includes('accdoc') ||
    low.includes('cash') ||
    ['b20chartofaccount', 'b20cashflow', 'b20expensecatg', 'b20asset', 'b20assettranstype', 'b30assetdoc'].includes(low)
  ) {
    return 'Kế toán tổng hợp & Tài sản';
  }
  if (low.startsWith('b20')) return 'Danh mục dùng chung';
  return 'Nghiệp vụ ERP';
}

export function listLocalSqliteDatabases() {
  if (!fs.existsSync(DATABASE_DIR)) return [];
  const entries = fs.readdirSync(DATABASE_DIR, { withFileTypes: true });
  const results = [];
  for (const ent of entries) {
    if (!ent.isFile() || !ent.name.toLowerCase().endsWith('.db')) continue;
    const dbName = ent.name.slice(0, -3);
    const fullPath = path.join(DATABASE_DIR, ent.name);
    let tableCount = 0;
    try {
      const db = new DatabaseSync(fullPath, { open: true, readOnly: true });
      const row = db
        .prepare("SELECT COUNT(*) AS cnt FROM sqlite_master WHERE type='table' AND name NOT LIKE 'sqlite_%'")
        .get();
      tableCount = Number(row?.cnt || 0);
      db.close();
    } catch {
      // Ignore table count error
    }
    results.push({
      name: dbName,
      filePath: fullPath,
      engine: 'sqlite',
      isFileDb: true,
      tableCount,
    });
  }
  return results;
}

export function resolveLocalSqliteDbPath(dbName) {
  if (!dbName || !fs.existsSync(DATABASE_DIR)) return null;
  const targetLow = `${String(dbName).trim().toLowerCase()}.db`;
  const entries = fs.readdirSync(DATABASE_DIR, { withFileTypes: true });
  for (const ent of entries) {
    if (ent.isFile() && ent.name.toLowerCase() === targetLow) {
      return path.join(DATABASE_DIR, ent.name);
    }
  }
  return null;
}

// Sáu bảng phân hệ kho cũ đã được đồng bộ sang bảng BRAVO (b20item, b30accdoc*, b30openinventory...).
// Chúng vẫn nằm trong CSDL nhưng không còn thuộc lược đồ sản phẩm sử dụng.
export const LEGACY_TABLES = new Set(['dmvt', 'dmkho', 'dmdt', 'ct', 'ctct', 'ton_dau']);
export const INTERNAL_AUTH_TABLES = new Set(['app_users']);

// Chỉ ẩn bảng cũ khi CSDL đã có bảng BRAVO tương ứng, và luôn ẩn bảng xác thực nội bộ khỏi lược đồ AI.
export function hideLegacyTables(names) {
  const synced = names.some((n) => String(n).toLowerCase() === 'b30accdocsales1');
  return names.filter((n) => {
    const low = String(n).toLowerCase();
    if (INTERNAL_AUTH_TABLES.has(low)) return false;
    return !synced || !LEGACY_TABLES.has(low);
  });
}

function visibleTableFilter(db) {
  const synced = db.prepare("SELECT 1 FROM sqlite_master WHERE type='table' AND name = 'b30accdocsales1'").get();
  return (name) => {
    const low = name.toLowerCase();
    if (INTERNAL_AUTH_TABLES.has(low)) return false;
    return !synced || !LEGACY_TABLES.has(low);
  };
}

export const FIELDLIST_COLUMNS = 'mastertable, masterfield, table_name, field_name, parenttable_, parentkey_, childkey_';

// Cặp đầu phiếu - chi tiết của BRAVO mà từ điển b00fieldlist để trống parenttable_.
const STRUCTURAL_EDGES = [
  ['b30accdocsales1', 'stt', 'b30accdocsales', 'stt'],
  ['b30accdocpurchase1', 'stt', 'b30accdocpurchase', 'stt'],
  ['b30bizdocdetailpo', 'bizdocid', 'b30bizdocpo', 'bizdocid'],
  ['b30bizdocdetailso', 'bizdocid', 'b30bizdocso', 'bizdocid'],
  ['b30accdocitem1', 'stt', 'b30accdocitem', 'stt'],
  ['b30accdocitem2', 'stt', 'b30accdocitem', 'stt'],
  ['b30accdocitem3', 'stt', 'b30accdocitem', 'stt'],
  ['b30accdoccashreceipt', 'stt', 'b30accdoc', 'stt'],
  ['b30accdoccashpayment', 'stt', 'b30accdoc', 'stt'],
  ['b30accdocjournalentry', 'stt', 'b30accdoc', 'stt'],
  ['b30accdocother', 'stt', 'b30accdoc', 'stt'],
  ['b20bomdetail', 'parentid', 'b20bom', 'id'],
  ['b30hrmdocdetail', 'hrmdocid', 'b30hrmdoc', 'hrmdocid'],
  ['b30statsdocdetail', 'statsdocid', 'b30statsdoc', 'statsdocid'],
  ['b30stationeryreqdetail', 'stationeryreqid', 'b30stationeryreq', 'id'],
  ['b30generalledger', 'account', 'b20chartofaccount', 'code'],
  ['b30generalledger', 'crspaccount', 'b20chartofaccount', 'code'],
  ['b20currencydetail', 'currencycode', 'b20currency', 'code'],
  ['b30assetdoc', 'assetid', 'b20asset', 'id'],
];

// Tên view logic trong b00fieldlist được quy về bảng gốc.
const VIEW_ALIASES = {
  b30accdocsaleshdr: 'b30accdocsales',
  b30accdocpurchasehdr: 'b30accdocpurchase',
  b20customerall: 'b20customer',
  b20itemall: 'b20item',
};

/**
 * Quan hệ dùng cho truy hồi: cặp đầu phiếu - chi tiết, khóa ngoại vật lý và quan hệ khai báo trong b00fieldlist.
 * Dùng chung cho tệp SQLite và SQL Server để hai nguồn cho cùng một lược đồ.
 */
export function buildErpRelationships(tableNames, physicalFks = [], fieldRows = []) {
  const canonical = new Map(tableNames.map((t) => [String(t).toLowerCase(), String(t)]));
  const fkLookup = new Map();
  const seen = new Set();
  const relationships = [];
  const resolve = (name) => {
    const key = String(name).trim().toLowerCase();
    return canonical.get(VIEW_ALIASES[key] || key);
  };

  const addRel = (fromT, fromC, toT, toC) => {
    const ft = resolve(fromT);
    const tt = resolve(toT);
    if (!ft || !tt || ft === tt) return;
    const fc = String(fromC).trim().toLowerCase();
    const tc = String(toC).trim().toLowerCase();
    const key = `${ft}|${fc}->${tt}|${tc}`;
    if (!seen.has(key)) {
      seen.add(key);
      relationships.push({ fromTable: ft, fromColumn: fc, toTable: tt, toColumn: tc });
    }
    const fkKey = `${ft.toLowerCase()}.${fc}`;
    if (!fkLookup.has(fkKey)) fkLookup.set(fkKey, { toTable: tt, toColumn: tc });
  };

  const has = (v) => v !== null && v !== undefined && String(v).trim() !== '' && String(v).trim() !== 'NULL';
  for (const [ft, fc, tt, tc] of STRUCTURAL_EDGES) addRel(ft, fc, tt, tc);
  for (const fk of physicalFks) addRel(fk.fromTable, fk.fromColumn, fk.toTable, fk.toColumn);
  for (const r of fieldRows) {
    if (has(r.table_name) && has(r.field_name) && has(r.mastertable) && has(r.masterfield)) {
      addRel(r.table_name, r.field_name, r.mastertable, r.masterfield);
    }
    if (has(r.table_name) && has(r.childkey_) && has(r.parenttable_) && has(r.parentkey_)) {
      addRel(r.table_name, r.childkey_, r.parenttable_, r.parentkey_);
    }
  }
  return { relationships, fkLookup };
}

export function fetchSqliteSchema(databaseName) {
  const dbPath = resolveLocalSqliteDbPath(databaseName);
  if (!dbPath) {
    throw new Error(`Không tìm thấy file database "${databaseName}.db" trong thư mục database/`);
  }

  const db = new DatabaseSync(dbPath, { open: true, readOnly: true });
  try {
    const rawTables = db
      .prepare("SELECT name FROM sqlite_master WHERE type='table' AND name NOT LIKE 'sqlite_%' ORDER BY name")
      .all()
      .map((r) => String(r.name))
      .filter(visibleTableFilter(db));
    const tCanonical = new Map(rawTables.map((t) => [t.toLowerCase(), t]));

    const descriptions = new Map();
    if (tCanonical.has('b00filelist')) {
      try {
        const descRows = db
          .prepare(`SELECT tablename, createlogcollist_ FROM "${tCanonical.get('b00filelist')}"`)
          .all();
        for (const r of descRows) {
          if (r.tablename && r.createlogcollist_) {
            descriptions.set(String(r.tablename).toLowerCase(), String(r.createlogcollist_));
          }
        }
      } catch {
        // Optional dictionary table
      }
    }

    const physicalFks = rawTables.flatMap((tname) =>
      db.prepare(`PRAGMA foreign_key_list("${tname}")`).all()
        .filter((fk) => fk.table && fk.from && fk.to)
        .map((fk) => ({ fromTable: tname, fromColumn: fk.from, toTable: fk.table, toColumn: fk.to }))
    );

    let fieldRows = [];
    if (tCanonical.has('b00fieldlist')) {
      try {
        fieldRows = db
          .prepare(`SELECT ${FIELDLIST_COLUMNS} FROM "${tCanonical.get('b00fieldlist')}"`)
          .all();
      } catch {
        // Optional field dictionary
      }
    }

    const { relationships, fkLookup } = buildErpRelationships(rawTables, physicalFks, fieldRows);

    const tables = rawTables.map((tname) => {
      const desc = descriptions.get(tname.toLowerCase()) || '';
      let rowCount = 0;
      try {
        const cntRow = db.prepare(`SELECT COUNT(*) AS cnt FROM "${tname}"`).get();
        rowCount = Number(cntRow?.cnt || 0);
      } catch {
        rowCount = 0;
      }
      const colsRaw = db.prepare(`PRAGMA table_info("${tname}")`).all();
      const columns = colsRaw.map((c) => {
        const colName = String(c.name);
        const fkTarget = fkLookup.get(`${tname.toLowerCase()}.${colName.toLowerCase()}`);
        const isPk = Boolean(c.pk);
        const isFk = Boolean(fkTarget);
        const entry = {
          name: colName,
          type: String(c.type || 'NVARCHAR'),
          isPk,
          isFk,
          nullable: !c.notnull && !isPk,
          description: isFk && fkTarget
            ? `Cột ${colName} (${String(c.type || 'NVARCHAR')}) -> ${fkTarget.toTable}.${fkTarget.toColumn}`
            : `Cột ${colName} (${String(c.type || 'NVARCHAR')})`,
        };
        if (fkTarget) {
          entry.fkRef = `${fkTarget.toTable}(${fkTarget.toColumn})`;
        }
        return entry;
      });
      return {
        name: tname,
        fullName: `dbo.${tname}`,
        rowCount,
        module: inferModuleFromName(tname, desc),
        description: desc || `Bảng ${tname} (SQLite File DB)`,
        columns,
      };
    });

    const formattedRels = relationships.map((r) => ({
      ...r,
      description: `${r.fromTable}.${r.fromColumn} -> ${r.toTable}.${r.toColumn}`,
    }));

    const canonicalName = path.basename(dbPath, '.db');
    return {
      databaseName: canonicalName,
      source: 'sqlite-file',
      server: dbPath,
      tables,
      relationships: formattedRels,
    };
  } finally {
    db.close();
  }
}

function registerTsqlCompatibilityFunctions(db) {
  // Note: ISNULL and IIF are reserved keywords in SQLite grammar (expr ISNULL),
  // so ISNULL(...) is transpiled to COALESCE(...) and IIF(...) is built into SQLite >= 3.32.
  db.function('LEN', { deterministic: true }, (s) => (s === null || s === undefined ? null : String(s).length));
  db.function('LEFT', { deterministic: true }, (s, n) =>
    s === null || s === undefined ? null : String(s).slice(0, Math.max(0, Number(n) || 0))
  );
  db.function('RIGHT', { deterministic: true }, (s, n) => {
    if (s === null || s === undefined) return null;
    const str = String(s);
    const len = Math.max(0, Number(n) || 0);
    return len === 0 ? '' : str.slice(-len);
  });
  db.function('CHARINDEX', { deterministic: true }, (sub, str, start = 1) => {
    if (sub === null || str === null) return 0;
    const pos = String(str).toLowerCase().indexOf(String(sub).toLowerCase(), Math.max(0, Number(start) - 1));
    return pos === -1 ? 0 : pos + 1;
  });
  db.function('YEAR', { deterministic: true }, (d) => {
    if (!d) return null;
    const m = String(d).match(/^(\d{4})/);
    return m ? Number(m[1]) : null;
  });
  db.function('MONTH', { deterministic: true }, (d) => {
    if (!d) return null;
    const m = String(d).match(/^\d{4}-(\d{1,2})/);
    return m ? Number(m[1]) : null;
  });
  db.function('DAY', { deterministic: true }, (d) => {
    if (!d) return null;
    const m = String(d).match(/^\d{4}-\d{1,2}-(\d{1,2})/);
    return m ? Number(m[1]) : null;
  });
  db.function('GETDATE', () => new Date().toISOString().slice(0, 19).replace('T', ' '));
  db.function('SYSDATETIME', () => new Date().toISOString().slice(0, 19).replace('T', ' '));
}

function splitSqlStatements(sql) {
  const stmts = [];
  let cur = '';
  let inSingle = false;
  for (let i = 0; i < sql.length; i++) {
    const ch = sql[i];
    if (ch === "'" && sql[i - 1] !== '\\') {
      if (inSingle && sql[i + 1] === "'") {
        cur += "''";
        i++;
        continue;
      }
      inSingle = !inSingle;
      cur += ch;
      continue;
    }
    if (!inSingle && ch === ';') {
      if (cur.trim()) stmts.push(cur.trim());
      cur = '';
    } else {
      cur += ch;
    }
  }
  if (cur.trim()) stmts.push(cur.trim());
  return stmts;
}

export function transpileTsqlToSqlite(rawSql) {
  let sql = String(rawSql || '').trim();
  // Strip single-line and block comments carefully only for control noise
  sql = sql.replace(/^\s*SET\s+NOCOUNT\s+(ON|OFF)\s*;?/gim, '');
  sql = sql.replace(/^\s*SET\s+STATISTICS\s+(IO|TIME)\s+(ON|OFF)\s*;?/gim, '');
  sql = sql.replace(/^\s*USE\s+\[?[\w]+\]?\s*;?/gim, '');
  sql = sql.replace(/^\s*GO\s*$/gim, '');

  // Handle simple T-SQL DECLARE @var TYPE = literal; substitutions
  const vars = new Map();
  sql = sql.replace(
    /^\s*DECLARE\s+(@\w+)\s+[A-Za-z0-9_(),\s]+?=\s*([^;\n]+)\s*;?/gim,
    (_, varName, expr) => {
      let cleanExpr = expr.trim().replace(/^N'/, "'");
      if (/^GETDATE\(\s*\)$/i.test(cleanExpr)) {
        cleanExpr = `'${new Date().toISOString().slice(0, 10)}'`;
      }
      vars.set(varName.toLowerCase(), cleanExpr);
      return '';
    }
  );
  for (const [varName, valExpr] of vars.entries()) {
    const escaped = varName.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');
    sql = sql.replace(new RegExp(`${escaped}\\b`, 'gi'), valExpr);
  }

  // Strip schema prefixes (dbo.) and Unicode prefix N'...'
  sql = sql.replace(/\bdbo\./gi, '');
  sql = sql.replace(/\bN'([^']*(?:''[^']*)*)'/g, "'$1'");

  // T-SQL date literals 'YYYYMMDD' (the unambiguous format SQL Server accepts for DATETIME) -> ISO 'YYYY-MM-DD',
  // because dates are stored as ISO text in SQLite and '2026-09-15' < '20260901' would silently be true.
  // Only after a comparison operator / BETWEEN / AND and only for plausible calendar dates.
  sql = sql.replace(
    /(>=|<=|<>|!=|=|>|<|\bBETWEEN\b|\bAND\b|\bIN\s*\()\s*'((?:19|20)\d{2})(0[1-9]|1[0-2])(0[1-9]|[12]\d|3[01])'/gi,
    (_, op, y, m, d) => `${op} '${y}-${m}-${d}'`
  );

  // Square brackets [Identifier] -> "Identifier"
  sql = sql.replace(/\[([^\]]+)\]/g, '"$1"');

  // Transpile T-SQL ISNULL(a, b) -> SQLite COALESCE(a, b)
  sql = sql.replace(/\bISNULL\s*\(/gi, 'COALESCE(');

  // Common T-SQL CAST/CONVERT patterns
  sql = sql.replace(/CONVERT\s*\(\s*(?:N?VARCHAR\s*(?:\(\s*\d+\s*\))?|CHAR\s*\(\s*\d+\s*\))\s*,\s*([^,]+?)\s*,\s*120\s*\)/gi, (_, col) => {
    return `substr(${col.trim()}, 1, 7)`;
  });
  sql = sql.replace(/FORMAT\s*\(\s*([^,]+?)\s*,\s*'yyyy-MM'\s*\)/gi, (_, col) => `substr(${col.trim()}, 1, 7)`);
  sql = sql.replace(/\bAS\s+N?VARCHAR(?:\s*\(\s*(?:\d+|MAX)\s*\))?/gi, 'AS TEXT');
  sql = sql.replace(/\bAS\s+(?:DECIMAL|NUMERIC|MONEY)\s*(?:\([^)]+\))?/gi, 'AS REAL');
  sql = sql.replace(/\bAS\s+DATE\b/gi, 'AS TEXT');

  // Rewrite #TempTable -> _tmp_TempTable (compatible inside SQLite session)
  sql = sql.replace(/#([A-Za-z0-9_]+)/g, '_tmp_$1');

  // Process statement-by-statement for SELECT TOP N -> LIMIT N and DROP TABLE IF EXISTS
  const convertedStmts = [];
  for (let stmt of splitSqlStatements(sql)) {
    // Strip standalone DECLARE without initializer or PRINT
    if (/^(?:DECLARE|PRINT)\b/i.test(stmt)) continue;

    // Convert `SELECT ... INTO _tmp_X FROM ...` -> `CREATE TEMP TABLE IF NOT EXISTS _tmp_X AS SELECT ... FROM ...`
    stmt = stmt.replace(
      /^(SELECT[\s\S]+?)\bINTO\s+("_tmp_[^"\s]+"|_tmp_\w+)\s+(FROM\b[\s\S]+)$/i,
      'CREATE TEMP TABLE $2 AS $1 $3'
    );

    // `CREATE TABLE #X (...)` must stay session-local: without TEMP it would be written into the demo .db file for good.
    stmt = stmt.replace(/^CREATE\s+TABLE\s+(?!IF\b)("_tmp_[^"\s]+"|_tmp_\w+)/i, 'CREATE TEMP TABLE $1');

    // Convert `DROP TABLE IF EXISTS _tmp_X` / `OBJECT_ID('tempdb..') IS NOT NULL DROP TABLE`
    if (/OBJECT_ID\s*\(/i.test(stmt) && /DROP\s+TABLE\s+(_tmp_\w+)/i.test(stmt)) {
      const m = stmt.match(/DROP\s+TABLE\s+(_tmp_\w+)/i);
      if (m) stmt = `DROP TABLE IF EXISTS ${m[1]}`;
    }

    // Convert `SELECT DISTINCT TOP (N)` / `SELECT TOP N` into SQLite `LIMIT N`
    const topMatch = stmt.match(/^SELECT\s+(DISTINCT\s+)?TOP\s*\(?\s*(\d+)\s*\)?\s+([\s\S]+)$/i);
    if (topMatch && !/\bLIMIT\s+\d+\s*$/i.test(stmt)) {
      const distinctKw = topMatch[1] ? 'DISTINCT ' : '';
      const limitN = topMatch[2];
      stmt = `SELECT ${distinctKw}${topMatch[3]} LIMIT ${limitN}`;
    }

    convertedStmts.push(stmt);
  }
  return convertedStmts;
}

export function executeSqliteQuery(rawSql, config = {}) {
  const safety = validateQuerySafety(rawSql);
  if (!safety.safe) {
    return {
      status: 'error',
      errorMessage: safety.error,
      columns: [],
      rows: [],
      rowCount: 0,
      executionTimeSec: 0,
    };
  }
  // Phân loại trên mã đã bỏ chú thích và chuỗi: ký hiệu `#x` trong chú thích không còn mở quyền ghi.
  if (safety.risk === 'modify') {
    return {
      status: 'error',
      errorMessage: `Chế độ demo file ${config.database || 'Bravo10R2_Demo'}.db chỉ cho phép truy vấn đọc (SELECT / WITH) và bảng tạm #x; câu lệnh có ${safety.reasons.join('; ')}.`,
      columns: [],
      rows: [],
      rowCount: 0,
      executionTimeSec: 0,
    };
  }

  const dbPath = resolveLocalSqliteDbPath(config.database || 'Bravo10R2_Demo');
  if (!dbPath) {
    return {
      status: 'error',
      errorMessage: `Không tìm thấy file database "${config.database}.db" trong database/.`,
      columns: [],
      rows: [],
      rowCount: 0,
      executionTimeSec: 0,
    };
  }

  const t0 = performance.now();
  // Luôn mở file ở chế độ chỉ đọc: bảng tạm (CREATE TEMP TABLE) nằm trong cơ sở dữ liệu tạm của kết nối,
  // không ghi vào file .db.
  const hasTempTables = safety.risk === 'temp';
  const db = new DatabaseSync(dbPath, { open: true, readOnly: true });
  try {
    registerTsqlCompatibilityFunctions(db);

    const statements = transpileTsqlToSqlite(rawSql);
    if (statements.length === 0) {
      return {
        status: 'error',
        errorMessage: 'Không có câu lệnh SQL hợp lệ để thực thi.',
        columns: [],
        rows: [],
        rowCount: 0,
        executionTimeSec: 0,
      };
    }

    let finalRows = [];
    for (let i = 0; i < statements.length; i++) {
      const stmtSql = statements[i];
      const isLast = i === statements.length - 1;
      if (!isLast && /^(?:CREATE\s+TEMP|DROP\s+TABLE)/i.test(stmtSql)) {
        db.exec(stmtSql);
      } else {
        const prepared = db.prepare(stmtSql);
        if (/^(?:SELECT|WITH|PRAGMA)\b/i.test(stmtSql)) {
          finalRows = prepared.all();
        } else if (!hasTempTables) {
          throw new Error('Chỉ cho phép truy vấn SELECT/WITH trên File DB.');
        } else {
          prepared.run();
        }
      }
    }

    const executionTimeSec = Number(((performance.now() - t0) / 1000).toFixed(3));
    const columns = finalRows.length > 0 ? Object.keys(finalRows[0]) : ['Ket_Qua'];
    const maxShow = 500;
    const truncated = finalRows.length > maxShow;
    const shownRows = truncated ? finalRows.slice(0, maxShow) : finalRows;

    const rows =
      finalRows.length === 0 && columns[0] === 'Ket_Qua'
        ? []
        : shownRows.map((r) => {
            const obj = {};
            for (const c of columns) {
              obj[c] = r[c] === undefined || r[c] === null ? null : r[c];
            }
            return obj;
          });

    return {
      status: 'success',
      columns: finalRows.length > 0 ? columns : [],
      rows,
      rowCount: finalRows.length,
      executionTimeSec,
      isReadOnly: safety.isReadOnly,
      databaseEngine: 'sqlite_file',
    };
  } catch (err) {
    return {
      status: 'error',
      errorMessage: `Lỗi thực thi SQLite (${path.basename(dbPath)}): ${err instanceof Error ? err.message : String(err)}`,
      columns: [],
      rows: [],
      rowCount: 0,
      executionTimeSec: Number(((performance.now() - t0) / 1000).toFixed(3)),
    };
  } finally {
    db.close();
  }
}
