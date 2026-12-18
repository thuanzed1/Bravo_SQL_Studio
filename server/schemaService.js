import { executeQuery, getEngineConfig } from './sqlEngine.js';
import {
  FIELDLIST_COLUMNS, buildErpRelationships, fetchSqliteSchema, hideLegacyTables, resolveLocalSqliteDbPath
} from './sqliteEngine.js';

let cachedSchema = null;
let cachedDb = null;
let cachedTime = 0;
const CACHE_TTL = 30000; // 30s cache

export function invalidateSchemaCache() {
  cachedSchema = null;
  cachedDb = null;
  cachedTime = 0;
}

export async function fetchLiveSchema(config = {}, forceRefresh = false) {
  const cfg = getEngineConfig(config);
  const dbName = cfg.database || 'Bravo10R2_Demo_SQL';

  if (!forceRefresh && cachedSchema && cachedDb === dbName && (Date.now() - cachedTime < CACHE_TTL)) {
    return cachedSchema;
  }

  if (resolveLocalSqliteDbPath(dbName)) {
    const sqliteResult = fetchSqliteSchema(dbName);
    cachedSchema = sqliteResult;
    cachedDb = dbName;
    cachedTime = Date.now();
    return sqliteResult;
  }

  const tablesSql = `
SELECT 
    t.name AS tableName,
    SCHEMA_NAME(t.schema_id) AS schemaName,
    SUM(p.rows) AS TotalRows
FROM sys.tables t
INNER JOIN sys.partitions p ON t.object_id = p.object_id
WHERE p.index_id IN (0, 1)
GROUP BY t.name, t.schema_id
ORDER BY t.name;
`;

  // Ghép vòng lặp, không ORDER BY: bản dùng truy vấn con tương quan và sắp xếp phải chờ cấp bộ nhớ của SQL Server,
  // trên máy ít RAM mất vài phút nên hết thời gian chờ và bảng hiện ra không có cột. Thứ tự cột được xếp ở dưới.
  const columnsSql = `
SELECT 
    t.name AS tableName,
    c.column_id AS columnId,
    c.name AS columnName,
    tp.name AS dataType,
    c.is_nullable AS isNullable,
    CASE WHEN pk.column_id IS NULL THEN 0 ELSE 1 END AS isPk,
    CASE WHEN fk.parent_column_id IS NULL THEN 0 ELSE 1 END AS isFk,
    ISNULL(rt.name + '(' + rc.name + ')', '') AS fkRef,
    ISNULL(cc.definition, '') AS checkConstraint,
    ISNULL(dc.definition, '') AS defaultValue
FROM sys.tables t
INNER JOIN sys.columns c ON t.object_id = c.object_id
INNER JOIN sys.types tp ON c.user_type_id = tp.user_type_id
LEFT JOIN (SELECT ic.object_id, ic.column_id FROM sys.indexes i
           INNER JOIN sys.index_columns ic ON ic.object_id = i.object_id AND ic.index_id = i.index_id
           WHERE i.is_primary_key = 1) pk ON pk.object_id = c.object_id AND pk.column_id = c.column_id
LEFT JOIN (SELECT parent_object_id, parent_column_id, MIN(referenced_object_id) AS refObj, MIN(referenced_column_id) AS refCol
           FROM sys.foreign_key_columns GROUP BY parent_object_id, parent_column_id) fk
       ON fk.parent_object_id = c.object_id AND fk.parent_column_id = c.column_id
LEFT JOIN sys.tables rt ON rt.object_id = fk.refObj
LEFT JOIN sys.columns rc ON rc.object_id = fk.refObj AND rc.column_id = fk.refCol
LEFT JOIN sys.check_constraints cc ON cc.parent_object_id = c.object_id AND cc.parent_column_id = c.column_id
LEFT JOIN sys.default_constraints dc ON dc.parent_object_id = c.object_id AND dc.parent_column_id = c.column_id
OPTION (LOOP JOIN, MAXDOP 1);
`;

  const relsSql = `
SELECT 
    OBJECT_NAME(fk.parent_object_id) AS fromTable,
    COL_NAME(fkc.parent_object_id, fkc.parent_column_id) AS fromColumn,
    OBJECT_NAME(fk.referenced_object_id) AS toTable,
    COL_NAME(fkc.referenced_object_id, fkc.referenced_column_id) AS toColumn,
    fk.name AS fkName,
    fk.object_id AS constraintId
FROM sys.foreign_keys fk
INNER JOIN sys.foreign_key_columns fkc ON fk.object_id = fkc.constraint_object_id;
`;

  // Máy ít RAM: truy vấn siêu dữ liệu có thể mất hàng chục giây, nên cho thời gian chờ dài hơn câu lệnh thường.
  const metaCfg = { ...cfg, timeoutMs: 90000 };

  try {
    const [tablesRes, colsRes, relsRes] = await Promise.all([
      executeQuery(tablesSql, metaCfg),
      executeQuery(columnsSql, metaCfg),
      executeQuery(relsSql, metaCfg)
    ]);
    // Không nhận lược đồ thiếu: bảng không có cột sẽ làm hỏng chỉ mục truy hồi và prompt.
    const failed = [tablesRes, colsRes, relsRes].find(r => r.status === 'error');
    if (failed) throw new Error(failed.errorMessage);
    if (tablesRes.rows?.length && !colsRes.rows?.some(c => c.columnName)) {
      throw new Error('Không đọc được danh sách cột (SQL Server phản hồi quá chậm), hãy đồng bộ lại.');
    }

    const colsByTable = {};
    const ordered = [...(colsRes.rows || [])].sort((a, b) => Number(a.columnId) - Number(b.columnId));
    for (const c of ordered) {
      if (!colsByTable[c.tableName]) colsByTable[c.tableName] = [];
      colsByTable[c.tableName].push({
        name: c.columnName,
        type: c.dataType,
        isPk: c.isPk === 1 || c.isPk === '1',
        isFk: c.isFk === 1 || c.isFk === '1',
        fkRef: c.fkRef || undefined,
        nullable: c.isNullable === 1 || c.isNullable === '1',
        defaultValue: c.defaultValue ? c.defaultValue.replace(/[()]/g, '') : undefined,
        checkConstraint: c.checkConstraint ? c.checkConstraint.replace(/[()]/g, '') : undefined,
        description: `Cột ${c.columnName} (${c.dataType})`
      });
    }

    // Từ điển dữ liệu BRAVO: b00filelist.createlogcollist_ giữ mô tả "[Phân hệ] nội dung" của từng bảng,
    // giống nguồn mô tả của bản file SQLite; không có bảng này thì rơi về mô tả chung.
    const descriptions = new Map();
    if ((tablesRes.rows || []).some(t => String(t.tableName).toLowerCase() === 'b00filelist')) {
      try {
        const dictRes = await executeQuery('SELECT tablename, createlogcollist_ FROM dbo.b00filelist;', metaCfg);
        for (const r of (dictRes.rows || [])) {
          if (r.tablename && r.createlogcollist_) descriptions.set(String(r.tablename).trim().toLowerCase(), String(r.createlogcollist_).trim());
        }
      } catch {
        // thiếu quyền hoặc khác cấu trúc: dùng mô tả chung
      }
    }

    const visible = new Set(hideLegacyTables((tablesRes.rows || []).map(t => t.tableName)));
    // Quan hệ khai báo trong từ điển b00fieldlist (ERP ít khai báo khóa ngoại vật lý).
    let fieldRows = [];
    if ((tablesRes.rows || []).some(t => String(t.tableName).toLowerCase() === 'b00fieldlist')) {
      const fieldRes = await executeQuery(`SELECT ${FIELDLIST_COLUMNS} FROM dbo.b00fieldlist;`, metaCfg);
      // Lỗi 207 = từ điển khác cấu trúc: chỉ dùng khóa ngoại vật lý. Lỗi khác (quá thời gian...) thì báo lỗi.
      if (fieldRes.status === 'error' && !/Msg 207/.test(fieldRes.errorMessage)) throw new Error(fieldRes.errorMessage);
      fieldRows = fieldRes.rows || [];
    }
    const fkNames = new Map((relsRes.rows || []).map(r =>
      [`${r.fromTable}|${r.fromColumn}|${r.toTable}|${r.toColumn}`.toLowerCase(), r.fkName]));
    // Vector mô tả bảng lấy 8 quan hệ đầu tiên nên thứ tự phải ổn định: khóa ngoại theo bảng rồi ràng buộc mới nhất
    // trước, từ điển theo khóa chính (so theo mã ký tự) - đúng thứ tự mà bộ đo truy hồi đã dùng.
    const compare = (a, b) => (a < b ? -1 : a > b ? 1 : 0);
    const physicalFks = [...(relsRes.rows || [])].sort((a, b) =>
      compare(a.fromTable, b.fromTable) || Number(b.constraintId) - Number(a.constraintId));
    const fieldKey = (r) => [r.mastertable, r.masterfield, r.table_name, r.field_name].join('\u0001');
    fieldRows.sort((a, b) => compare(fieldKey(a), fieldKey(b)));
    const { relationships: erpRels, fkLookup } = buildErpRelationships([...visible], physicalFks, fieldRows);

    const tables = (tablesRes.rows || []).filter(t => visible.has(t.tableName)).map(t => ({
      name: t.tableName,
      fullName: `${t.schemaName || 'dbo'}.${t.tableName}`,
      rowCount: Number(t.TotalRows) || 0,
      description: descriptions.get(String(t.tableName).toLowerCase()) || `Bảng ${t.tableName} (Trực tiếp từ CSDL ${dbName})`,
      columns: (colsByTable[t.tableName] || []).map(c => {
        const target = fkLookup.get(`${t.tableName}.${c.name}`.toLowerCase());
        return target && !c.fkRef ? { ...c, isFk: true, fkRef: `${target.toTable}(${target.toColumn})` } : c;
      })
    }));

    const relationships = erpRels.map(r => {
      const fkName = fkNames.get(`${r.fromTable}|${r.fromColumn}|${r.toTable}|${r.toColumn}`.toLowerCase());
      const link = `${r.fromTable}.${r.fromColumn} -> ${r.toTable}.${r.toColumn}`;
      return { ...r, description: fkName ? `Khóa ngoại ${fkName}: ${link}` : link };
    });

    const result = {
      databaseName: dbName,
      tables,
      relationships,
      source: 'live-sql-server'
    };

    cachedSchema = result;
    cachedDb = dbName;
    cachedTime = Date.now();

    return result;
  } catch (err) {
    throw new Error(`Không thể lấy schema từ SQL Server: ${err.message}`);
  }
}
