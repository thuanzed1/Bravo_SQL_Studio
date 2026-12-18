import type {
  AgentFlowType,
  AttachedFile,
  ChatMessage,
  QueryResult,
  ReasoningStep,
  AiConfig,
  KnowledgeRule,
  RagConfig,
  RagTelemetry,
  TableSchema,
  TableRelationship
} from '../types';
import {
  dispatchAiRequest,
  dispatchOptimizationRequest,
  dispatchConversionRequest,
  detectSqlDialect,
  retrieveRelevantSchemaContext
} from './aiClient';
import { TABLES_SCHEMA, RELATIONSHIPS } from '../data/quanLyKhoSchema';
import { formatBravoSql } from './sqlFormatter';
import { extractAllRoutines } from './fileModifier';
import type { ParsedRoutine } from './fileModifier';

export function parseSlashCommand(input: string): { command: string | null; query: string } {
  const trimmed = input.trim();
  if (trimmed.startsWith('/')) {
    const spaceIdx = trimmed.indexOf(' ');
    if (spaceIdx === -1) {
      return { command: trimmed.toLowerCase(), query: '' };
    }
    return {
      command: trimmed.substring(0, spaceIdx).toLowerCase(),
      query: trimmed.substring(spaceIdx + 1).trim()
    };
  }
  return { command: null, query: trimmed };
}

const SQL_START_REGEX = /\b(IF\s+OBJECT_ID|DECLARE|WITH|SELECT|INSERT|UPDATE|DELETE|CREATE|ALTER)\b/i;

/**
 * Xác định thủ tục/đối tượng cụ thể mà lập trình viên nhắc tới trong câu yêu cầu (so khớp với file đính kèm).
 */
export function detectTargetRoutineInFile(query: string, fileContent?: string): ParsedRoutine | null {
  if (!query || !fileContent?.trim()) return null;
  const routines = extractAllRoutines(fileContent);
  if (routines.length === 0) return null;

  for (const routine of routines) {
    const escaped = routine.name.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');
    const nameRegex = new RegExp(`(?:^|[^A-Za-z0-9_])${escaped}(?=$|[^A-Za-z0-9_])`, 'i');
    if (nameRegex.test(query)) {
      return routine;
    }
  }
  return null;
}

export function extractSqlForOptimization(
  query: string,
  attachedFile?: AttachedFile | null,
  history: { role: string; content: string }[] = []
): { rawSql: string; userNote: string; targetRoutineName?: string } | null {
  if (attachedFile?.content?.trim()) {
    const routines = extractAllRoutines(attachedFile.content);
    const targeted = detectTargetRoutineInFile(query, attachedFile.content);
    if (targeted) {
      return {
        rawSql: targeted.text,
        userNote: query.trim(),
        targetRoutineName: targeted.name
      };
    }
    return {
      rawSql: attachedFile.content.trim(),
      userNote: query.trim(),
      targetRoutineName: routines.length === 1 ? routines[0].name : undefined
    };
  }

  const fence = query.match(/```(?:sql|tsql|pgsql|postgresql)?\s*\n?([\s\S]*?)```/i);
  if (fence && fence[1].trim()) {
    return {
      rawSql: fence[1].trim(),
      userNote: query.replace(fence[0], '').trim()
    };
  }

  const sqlStartMatch = query.match(SQL_START_REGEX);
  if (sqlStartMatch && sqlStartMatch.index !== undefined) {
    const candidate = query.slice(sqlStartMatch.index).trim();
    const hasSqlStructure =
      /\bFROM\b/i.test(candidate) ||
      /\bINTO\b/i.test(candidate) ||
      /\bSET\b/i.test(candidate) ||
      /\bPROCEDURE\b|\bPROC\b|\bVIEW\b|\bFUNCTION\b/i.test(candidate);

    if (hasSqlStructure) {
      return {
        rawSql: candidate,
        userNote: query.slice(0, sqlStartMatch.index).trim()
      };
    }
  }

  // Fallback: Lấy khối SQL gần nhất từ lịch sử hội thoại nếu người dùng gõ "/optimize câu lệnh trên..."
  for (let i = history.length - 1; i >= 0; i--) {
    const h = history[i];
    const histFence = h.content.match(/```(?:sql|tsql|pgsql|postgresql)?\s*\n?([\s\S]*?)```/i);
    if (histFence && histFence[1].trim()) {
      return {
        rawSql: histFence[1].trim(),
        userNote: query.trim() || 'Tối ưu câu lệnh SQL phía trên theo chuẩn quy tắc BRAVO ERP (bảng tạm + UNION ALL / Single-Pass Scan)'
      };
    }
  }

  return null;
}

export function resolveAgentFlow(
  input: string,
  attachedFile?: AttachedFile | null
): AgentFlowType {
  const { command, query } = parseSlashCommand(input);

  if (command === '/convert') return 'convert';
  if (command === '/optimize') return 'optimize';
  if (command === '/explain' || command === '/debug' || command === '/diff' || command === '/schema') {
    return 'assist';
  }
  if (command === '/query' || command === '/tonkho') return 'generate';

  const hasOptimizeIntent = /(?:^|[^\p{L}\p{N}_])(tối ưu|toi uu|optimize|refactor)(?=$|[^\p{L}\p{N}_])/iu.test(query);
  if (hasOptimizeIntent && (attachedFile?.content?.trim() || extractSqlForOptimization(query, null))) {
    return 'optimize';
  }

  return 'generate';
}

function buildMissingSqlForOptimizeMessage(id: string, timeStr: string, providerUsed: string): ChatMessage {
  return {
    id,
    role: 'agent',
    timestamp: timeStr,
    flowType: 'optimize',
    commandType: '/optimize',
    providerUsed,
    content: `### Chưa có mã nguồn SQL thô để tối ưu (Luồng 2)

Hệ thống đã tách riêng **2 luồng xử lý độc lập**:
- **Luồng 1 (Sinh SQL mới)**: Mô tả yêu cầu bằng tiếng Việt (hoặc dùng \`/query\`, \`/tonkho\`) — AI tự động sinh câu lệnh **đã tối ưu chuẩn BRAVO ngay từ đầu**.
- **Luồng 2 (Tối ưu SQL thô)**: Khi bạn đã tự dựng thô một đoạn SQL hoặc Stored Procedure, hãy đưa mã nguồn đó vào lệnh \`/optimize\` để AI phân tích điểm nghẽn và tái cấu trúc.

**Cách sử dụng Luồng 2:**
1. Dán trực tiếp đoạn SQL thô ngay sau lệnh \`/optimize\`, hoặc
2. Bấm nút **Đính kèm (.sql)** rồi gõ \`/optimize\` (có thể kèm ghi chú phạm vi cần tối ưu).

\`\`\`sql
-- Ví dụ dán đoạn SQL thô cần tối ưu:
/optimize SELECT o.itemid, (SELECT name FROM b20item WHERE id = o.itemid) AS Ten_vt, o.quantity
FROM b30openinventory o
WHERE o.fiscalyear = 2025 AND o.period = 1 AND o.warehouseid = 1
\`\`\``,
    tips: 'Mẹo: Chọn tab mẫu hoặc dán trực tiếp câu query thô bạn đang viết vào sau lệnh /optimize.'
  };
}

function buildMockOptimizeResponse(
  id: string,
  timeStr: string,
  rawSql: string,
  userNote: string,
  attachedFile?: AttachedFile | null,
  targetRoutineName?: string
): ChatMessage {
  const issues: string[] = [];
  const hasSubqueryInSelect = /SELECT[\s\S]*?\(\s*SELECT\b/i.test(rawSql);
  const subqueryJoinCount = (rawSql.match(/\bLEFT\s+JOIN\s*\(\s*SELECT\b/gi) || []).length;
  const hasDirectTonDauJoinCtct =
    /\bb30openinventory\b[\s\S]*?\bJOIN\b[\s\S]*?\bb30accdoc(?:purchase|sales)1\b/i.test(rawSql) ||
    /\bb30accdoc(?:purchase|sales)1\b[\s\S]*?\bJOIN\b[\s\S]*?\bb30openinventory\b/i.test(rawSql);
  const hasNonSargableYearFilter = /\bYEAR\s*\(\s*[a-zA-Z0-9_.]*docdate\s*\)/i.test(rawSql);
  const missingIsNull = /\bSUM\s*\(/i.test(rawSql) && !/\bISNULL\s*\(/i.test(rawSql);
  const hasTextInGroupBy = /\bGROUP\s+BY\b[\s\S]*?\b(name|unit|Ten_vt|Ten_Dt|Dvt)\b/i.test(rawSql);
  const isInventoryLogic = /\bb30openinventory\b/i.test(rawSql) && /\bb30accdoc(?:purchase|sales)1\b/i.test(rawSql);
  const isRevenueByPartnerProc =
    /\bsp_BaoCaoDoanhThuTheoDoiTuong\b/i.test(rawSql) ||
    (/\b(?:PROCEDURE|PROC)\b/i.test(rawSql) && /\bb20customer\b/i.test(rawSql) && /\bb30accdocsales1\b/i.test(rawSql));

  if (hasSubqueryInSelect) {
    issues.push('Phát hiện **Subquery phụ thuộc lồng trong `SELECT` list** (vi phạm Rule 1.1 — gây quét lặp `b20customer` theo từng dòng; cần chuyển sang `INNER JOIN`).');
  }
  if (hasNonSargableYearFilter) {
    issues.push('Điều kiện `YEAR(c.docdate) = @Nam` là **Non-SARGable** — làm SQL Server không tận dụng được Index trên `docdate` (cần chuyển sang khoảng `@Tu_Ngay` .. `@Den_Ngay_Sau`).');
  }
  if (subqueryJoinCount >= 2) {
    issues.push(`Phát hiện **${subqueryJoinCount} subquery \`LEFT JOIN\`** quét lặp lại bảng chi tiết chứng từ nhiều lần (Multi-Pass Scan).`);
  }
  if (hasDirectTonDauJoinCtct) {
    issues.push('Phát hiện **JOIN trực tiếp `b30openinventory` với bảng chi tiết chứng từ** (vi phạm Rule 1.7 — nguy cơ nhân đôi số dư tồn đầu Cartesian).');
  }
  if (missingIsNull) {
    issues.push('Thiếu hàm **`ISNULL(..., 0)`** trên các cột tổng hợp số lượng/thành tiền (vi phạm Rule 1.3).');
  }
  if (hasTextInGroupBy) {
    issues.push('`GROUP BY` đang chứa cột chuỗi mô tả dài (`name`/`unit`) — nên gom theo khóa mã và bọc `MAX()` (Rule 1.2).');
  }
  if (issues.length === 0) {
    issues.push('Chuẩn hóa cấu trúc theo Single-Pass / bảng tạm, ép kiểu `NUMERIC(18, 2)` và định dạng gom dòng BRAVO (Rule 1.11).');
  }

  const reasoningSteps: ReasoningStep[] = [
    {
      text: targetRoutineName
        ? `[Luồng 2 · Tối ưu SQL thô] Khoanh vùng đúng thủ tục "${targetRoutineName}" trong ${attachedFile?.name || 'mã nguồn'}`
        : `[Luồng 2 · Tối ưu SQL thô] Tiếp nhận ${attachedFile ? `file ${attachedFile.name}` : 'đoạn SQL thô của lập trình viên'}`,
      status: 'done'
    },
    { text: `Phát hiện ${issues.length} điểm cần cải thiện hiệu năng & chuẩn BRAVO`, status: 'done' },
    { text: userNote ? `Áp dụng phạm vi yêu cầu: ${userNote}` : 'Tái cấu trúc bảo toàn 100% logic nghiệp vụ đầu ra', status: 'done' }
  ];

  const wantsSalesOnly = /(xuất bán|xuat ban)/i.test(userNote);
  const lineSource = wantsSalesOnly
    ? 'dbo.b30accdocsales1'
    : `(SELECT customerid, docdate, quantity, amount, isactive FROM dbo.b30accdocsales1
        UNION ALL
        SELECT customerid, docdate, quantity, amount, isactive FROM dbo.b30accdocpurchase1)`;
  const procMatch = rawSql.match(/\b(?:PROCEDURE|PROC)\s+(?:\[?[a-zA-Z0-9_]+\]?\.)?\[?([a-zA-Z0-9_#]+)\]?/i);
  const procName = targetRoutineName || procMatch?.[1] || 'sp_BaoCaoDoanhThuTheoDoiTuong';

  const optimizedSql = isRevenueByPartnerProc
    ? `CREATE OR ALTER PROCEDURE [dbo].[${procName}]
    @Nam INT = 2025
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @Tu_Ngay DATE = DATEFROMPARTS(@Nam, 1, 1);
    DECLARE @Den_Ngay_Sau DATE = DATEADD(YEAR, 1, @Tu_Ngay);

    SELECT MAX(dt.code) AS Ma_Dt, MAX(dt.name) AS Ten_Dt,
        ISNULL(SUM(d.quantity), 0) AS Tong_So_Luong, ISNULL(SUM(d.amount), 0) AS Tong_Tien
    FROM ${lineSource} d
    INNER JOIN dbo.b20customer dt ON d.customerid = dt.id
    WHERE d.isactive = 1
        AND d.docdate >= @Tu_Ngay AND d.docdate < @Den_Ngay_Sau
    GROUP BY d.customerid
    ORDER BY Tong_Tien DESC;
END;
GO`
    : isInventoryLogic
      ? `IF OBJECT_ID('tempdb..#DW') IS NOT NULL DROP TABLE #DW;

SELECT itemid, quantity AS SL_Dau,
    CAST(0 AS NUMERIC(18, 2)) AS SL_Nhap,
    CAST(0 AS NUMERIC(18, 2)) AS SL_Xuat
INTO #DW
FROM dbo.b30openinventory
WHERE fiscalyear = N'2025' AND period = 1 AND warehouseid = (SELECT id FROM dbo.b20warehouse WHERE code = 'K01')

UNION ALL

SELECT itemid, CAST(0 AS NUMERIC(18, 2)), quantity, CAST(0 AS NUMERIC(18, 2))
FROM dbo.b30accdocpurchase1
WHERE isactive = 1 AND warehouseid = (SELECT id FROM dbo.b20warehouse WHERE code = 'K01')
    AND docdate >= '2025-01-01' AND docdate < '2025-02-01'

UNION ALL

SELECT itemid, CAST(0 AS NUMERIC(18, 2)), CAST(0 AS NUMERIC(18, 2)), quantity
FROM dbo.b30accdocsales1
WHERE isactive = 1 AND warehouseid = (SELECT id FROM dbo.b20warehouse WHERE code = 'K01')
    AND docdate >= '2025-01-01' AND docdate < '2025-02-01';

SELECT MAX(vt.code) AS Ma_Vt, MAX(vt.name) AS Ten_vt, MAX(vt.unit) AS Dvt,
    ISNULL(SUM(dw.SL_Dau), 0) AS Ton_Dau_SL,
    ISNULL(SUM(dw.SL_Nhap), 0) AS Nhap_SL,
    ISNULL(SUM(dw.SL_Xuat), 0) AS Xuat_SL,
    ISNULL(SUM(dw.SL_Dau + dw.SL_Nhap - dw.SL_Xuat), 0) AS Ton_Cuoi_SL
FROM #DW dw
INNER JOIN dbo.b20item vt ON dw.itemid = vt.id
GROUP BY dw.itemid
ORDER BY Ma_Vt;`
      : `SELECT MAX(vt.code) AS Ma_Vt, MAX(vt.name) AS Ten_vt, MAX(vt.unit) AS Dvt,
    ISNULL(SUM(o.quantity), 0) AS Ton_Dau_SL
FROM dbo.b30openinventory o
INNER JOIN dbo.b20item vt ON o.itemid = vt.id
WHERE o.fiscalyear = N'2025' AND o.period = 1 AND o.warehouseid = (SELECT id FROM dbo.b20warehouse WHERE code = 'K01')
GROUP BY o.itemid
ORDER BY Ma_Vt;`;

  const issueBullets = issues.map(item => `- ${item}`).join('\n');
  const titleSuffix = targetRoutineName ? ' (`' + targetRoutineName + '`)' : '';
  const strategyOld = isRevenueByPartnerProc
    ? 'Subquery phụ thuộc trên `SELECT` + `YEAR(docdate)` làm mất Index'
    : 'Quét lặp bảng hoặc subquery phụ thuộc theo dòng';
  const strategyNew = isRevenueByPartnerProc
    ? '`FROM` bảng chi tiết chứng từ, nối `b20customer` + khoảng ngày SARGable'
    : 'Gom 1 lượt qua `#DW` (`UNION ALL`) / `INNER JOIN` trực tiếp';
  const groupNew = isRevenueByPartnerProc
    ? '`GROUP BY d.customerid`, bọc `MAX(dt.name)` và `ISNULL(..., 0)`'
    : '`GROUP BY dw.itemid`, bọc `MAX()` và `ISNULL(..., 0)`';
  const scopeOld = isRevenueByPartnerProc && wantsSalesOnly
    ? 'Chưa lọc riêng loại chứng từ xuất bán'
    : 'Nguy cơ nhân đôi dòng hoặc tràn kiểu `INT`';
  const scopeNew = isRevenueByPartnerProc && wantsSalesOnly
    ? 'Lọc dòng xuất bán (`b30accdocsales1`) còn hiệu lực `isactive = 1`'
    : 'Ép `CAST(0 AS NUMERIC(18, 2))`, tách bạch Tồn đầu & Phát sinh';

  return {
    id,
    role: 'agent',
    timestamp: timeStr,
    flowType: 'optimize',
    commandType: '/optimize',
    ragChunkCount: 4,
    reasoningSteps,
    content: [
      `### 1. Chẩn đoán mã SQL thô đầu vào${titleSuffix}`,
      '',
      issueBullets,
      '',
      '### 2. Đối chiếu tối ưu (Before vs. After)',
      '',
      '| Tiêu chí | Code thô ban đầu | Bản tối ưu chuẩn BRAVO |',
      '| :--- | :--- | :--- |',
      `| **Chiến lược đọc dữ liệu** | ${strategyOld} | ${strategyNew} |`,
      `| **Gom nhóm & An toàn NULL** | Dễ lệch khi \`NULL\` hoặc nhóm nhiều cột text dài | ${groupNew} |`,
      `| **Phạm vi & Chứng từ** | ${scopeOld} | ${scopeNew} |`
    ].join('\n'),
    sql: formatBravoSql(optimizedSql),
    sqlTitle: targetRoutineName ? `Luồng 2 · Tối ưu ${targetRoutineName}` : 'Luồng 2 · Code đã tối ưu từ mã nguồn thô',
    attachedFile,
    targetRoutineName,
    providerUsed: 'Chế độ offline (Dữ liệu mẫu)',
    tips: 'Mẹo: Bấm nút Lưu vào file (Smart Patch) để ghi đè chính xác đoạn code đã tối ưu vào file gốc.'
  };
}

function generateBravoDemoMockResponse(
  id: string,
  timeStr: string,
  command: string | null,
  lower: string,
  ragTelemetry?: RagTelemetry
): ChatMessage | null {
  const stepRag = ragTelemetry && ragTelemetry.engine !== 'full-schema'
    ? `[Vector RAG · ${ragTelemetry.engine.toUpperCase()}] Truy xuất ${ragTelemetry.retrievedTableCount}/${ragTelemetry.totalTablesInDb} bảng (${ragTelemetry.retrievedHits.slice(0, 4).map(h => h.tableName).join(', ')}...), giảm ${ragTelemetry.tokenReductionPct}% token trong ${ragTelemetry.latencyMs}ms`
    : 'Đối chiếu lược đồ Bravo10R2_Demo_SQL (81 bảng)';

  if (lower.includes('công nợ') || lower.includes('phải thu') || lower.includes('quá hạn') || lower.includes('duedoc')) {
    const sql = `SELECT TOP 10 c.code AS Ma_KH, MAX(c.name) AS Ten_Khach_Hang,
    COUNT(dd.id) AS So_Hoa_Don,
    ISNULL(SUM(dd.dueamount), 0) AS Tong_Phai_Thu,
    ISNULL(SUM(dd.paidamount), 0) AS Da_Thu,
    ISNULL(SUM(dd.openpaidamount), 0) AS Con_Phai_Thu
FROM dbo.b30duedocsales dd
INNER JOIN dbo.b20customer c ON dd.customerid = c.id
WHERE dd.openpaidamount > 0
GROUP BY c.code
ORDER BY Con_Phai_Thu DESC;`;
    return {
      id, role: 'agent', timestamp: timeStr, flowType: 'generate',
      commandType: command || '/query',
      ragChunkCount: ragTelemetry?.retrievedTableCount || 8,
      ragTelemetry,
      reasoningSteps: [
        { text: stepRag, status: 'done' },
        { text: 'Ánh xạ bảng công nợ phải thu b30duedocsales và danh mục đối tượng b20customer', status: 'done' },
        { text: 'Sinh T-SQL tổng hợp OpenPaidAmount chuẩn BRAVO ERP', status: 'done' }
      ],
      content: 'Dưới đây là truy vấn báo cáo **Công nợ phải thu khách hàng còn nợ chưa thu** trên `Bravo10R2_Demo_SQL` (tổng hợp từ `b30duedocsales` nối `b20customer`):',
      sql: formatBravoSql(sql),
      sqlTitle: 'Bravo10R2_Demo_SQL · Công nợ phải thu khách hàng',
      providerUsed: 'Offline Vector RAG Engine',
      tips: 'Bấm "Chạy trên DB" để truy vấn trực tiếp dữ liệu tổng hợp trong Bravo10R2_Demo_SQL.'
    };
  }

  if (lower.includes('tồn kho') || lower.includes('currentinventory') || lower.includes('ton kho')) {
    const sql = `SELECT TOP 15 w.code AS Ma_Kho, MAX(w.name) AS Ten_Kho,
    i.code AS Ma_VT, MAX(i.name) AS Ten_Vat_Tu, MAX(i.unit) AS Dvt,
    ISNULL(SUM(ci.quantity), 0) AS So_Luong_Ton,
    ISNULL(SUM(ci.amount), 0) AS Gia_Tri_Ton
FROM dbo.b30currentinventory ci
INNER JOIN dbo.b20warehouse w ON ci.warehouseid = w.id
INNER JOIN dbo.b20item i ON ci.itemid = i.id
GROUP BY w.code, i.code
ORDER BY Gia_Tri_Ton DESC;`;
    return {
      id, role: 'agent', timestamp: timeStr, flowType: 'generate',
      commandType: command || '/tonkho',
      ragChunkCount: ragTelemetry?.retrievedTableCount || 8,
      ragTelemetry,
      reasoningSteps: [
        { text: stepRag, status: 'done' },
        { text: 'Ánh xạ bảng tồn kho b30currentinventory, b20warehouse, b20item', status: 'done' },
        { text: 'Gom nhóm theo Mã kho và Mã vật tư, bọc MAX() tên hiển thị', status: 'done' }
      ],
      content: 'Truy vấn **Báo cáo Tồn kho hiện tại theo kho và vật tư** trên `Bravo10R2_Demo_SQL`:',
      sql: formatBravoSql(sql),
      sqlTitle: 'Bravo10R2_Demo_SQL · Tồn kho hiện tại theo kho',
      providerUsed: 'Offline Vector RAG Engine',
      tips: 'Bấm "Chạy trên DB" để xem số lượng & giá trị tồn trực tiếp trên Bravo10R2_Demo_SQL.'
    };
  }

  if (lower.includes('lương') || lower.includes('payroll') || lower.includes('nhân viên') || lower.includes('chấm công')) {
    const sql = `SELECT d.code AS Ma_PB, MAX(d.name) AS Ten_Phong_Ban,
    COUNT(DISTINCT p.employeeid) AS So_Nhan_Vien,
    ROUND(AVG(p.work_day), 1) AS Ngay_Cong_TB,
    ISNULL(SUM(p.normal_ovt), 0) AS Tong_Gio_Tang_Ca,
    ISNULL(SUM(p.grosssalary), 0) AS Tong_Luong_Gross,
    ISNULL(SUM(p.netsalary), 0) AS Tong_Luong_Thuc_Linh
FROM dbo.b30hrmpayroll p
INNER JOIN dbo.b20dept d ON p.deptid = d.id
WHERE p.date >= '2026-10-01' AND p.date <= '2026-10-31'
GROUP BY d.code
ORDER BY Tong_Luong_Thuc_Linh DESC;`;
    return {
      id, role: 'agent', timestamp: timeStr, flowType: 'generate',
      commandType: command || '/query',
      ragChunkCount: ragTelemetry?.retrievedTableCount || 8,
      ragTelemetry,
      reasoningSteps: [
        { text: stepRag, status: 'done' },
        { text: 'Ánh xạ bảng lương b30hrmpayroll và phòng ban b20dept', status: 'done' },
        { text: 'Lọc SARGable kỳ lương 10/2026 và tổng hợp Gross/Net/Overtime', status: 'done' }
      ],
      content: 'Truy vấn **Tổng hợp bảng lương tháng 10/2026 theo phòng ban** trên `Bravo10R2_Demo_SQL`:',
      sql: formatBravoSql(sql),
      sqlTitle: 'Bravo10R2_Demo_SQL · Tổng hợp lương tháng 10/2026',
      providerUsed: 'Offline Vector RAG Engine',
      tips: 'Bấm "Chạy trên DB" để thực thi trực tiếp trên Bravo10R2_Demo_SQL.'
    };
  }

  if (lower.includes('văn phòng phẩm') || lower.includes('vpp') || lower.includes('stationery')) {
    const sql = `SELECT r.docno AS So_Phieu, MAX(r.docdate) AS Ngay_De_Nghi,
    MAX(dp.name) AS Phong_Ban, MAX(s.name) AS Ten_VPP,
    ISNULL(SUM(rd.quantity), 0) AS So_Luong,
    ISNULL(SUM(rd.amount), 0) AS Thanh_Tien
FROM dbo.b30stationeryreq r
INNER JOIN dbo.b30stationeryreqdetail rd ON rd.stationeryreqid = r.id
INNER JOIN dbo.b20stationery s ON rd.stationeryid = s.id
INNER JOIN dbo.b20dept dp ON r.deptid = dp.id
GROUP BY r.docno, s.code
ORDER BY Thanh_Tien DESC;`;
    return {
      id, role: 'agent', timestamp: timeStr, flowType: 'generate',
      commandType: command || '/query',
      ragChunkCount: ragTelemetry?.retrievedTableCount || 8,
      ragTelemetry,
      reasoningSteps: [
        { text: stepRag, status: 'done' },
        { text: 'Ánh xạ phân hệ Văn phòng phẩm: b30stationeryreq, b30stationeryreqdetail, b20stationery, b20dept', status: 'done' },
        { text: 'Sinh T-SQL liên kết Header-Detail qua stationeryreqid', status: 'done' }
      ],
      content: 'Truy vấn **Chi tiết đề nghị cấp phát văn phòng phẩm theo phòng ban** trên `Bravo10R2_Demo_SQL`:',
      sql: formatBravoSql(sql),
      sqlTitle: 'Bravo10R2_Demo_SQL · Cấp phát Văn phòng phẩm',
      providerUsed: 'Offline Vector RAG Engine',
      tips: 'Bấm "Chạy trên DB" để kiểm tra số liệu thực tế trên Bravo10R2_Demo_SQL.'
    };
  }

  if (!lower.includes('doanh thu') && !lower.includes('khách hàng')) return null;

  // Default Bravo10R2_Demo_SQL: Sales revenue by customer
  const sql = `SELECT TOP 5 c.code AS Ma_KH, MAX(c.name) AS Ten_Khach_Hang,
    COUNT(DISTINCT h.stt) AS So_Hoa_Don,
    ISNULL(SUM(d.amount), 0) AS Tong_Doanh_Thu,
    MAX(h.docdate) AS Ngay_GD_Cuoi
FROM dbo.b30accdocsales h
INNER JOIN dbo.b30accdocsales1 d ON h.stt = d.stt
INNER JOIN dbo.b20customer c ON h.customerid = c.id
WHERE h.docdate >= '2026-01-01' AND h.docdate <= '2026-12-31'
GROUP BY c.code
ORDER BY Tong_Doanh_Thu DESC;`;
  return {
    id, role: 'agent', timestamp: timeStr, flowType: 'generate',
    commandType: command || '/query',
    ragChunkCount: ragTelemetry?.retrievedTableCount || 8,
    ragTelemetry,
    reasoningSteps: [
      { text: stepRag, status: 'done' },
      { text: 'Ánh xạ chứng từ bán hàng b30accdocsales - b30accdocsales1 - b20customer', status: 'done' },
      { text: 'Áp dụng GROUP BY 1 trường c.code và lọc khoảng ngày SARGable', status: 'done' }
    ],
    content: 'Dưới đây là truy vấn **Top 5 khách hàng có doanh thu bán hàng cao nhất năm 2026** trên `Bravo10R2_Demo_SQL`:',
    sql: formatBravoSql(sql),
    sqlTitle: 'Bravo10R2_Demo_SQL · Top 5 Khách hàng doanh thu 2026',
    providerUsed: 'Offline Vector RAG Engine',
    tips: 'Bấm "Chạy trên DB" để thực thi trực tiếp trên Bravo10R2_Demo_SQL.'
  };
}

// Gọi mô hình thất bại: chỉ báo lỗi. Không đưa câu lệnh mẫu vào chỗ câu trả lời vì dễ bị hiểu là kết quả của yêu cầu.
function buildAiErrorMessage(id: string, timeStr: string, provider: string, flow: ChatMessage['flowType'], err: any): ChatMessage {
  return {
    id,
    role: 'agent',
    timestamp: timeStr,
    flowType: flow,
    content: `**Chưa sinh được câu lệnh.** Không gọi được ${provider.toUpperCase()}: ${err?.message || 'lỗi không xác định'}\n\nKiểm tra mạng và khóa API trong phần cấu hình mô hình, rồi gửi lại yêu cầu.`,
    providerUsed: provider
  };
}

// Offline mock response generator
export function generateMockResponse(
  input: string,
  attachedFile?: AttachedFile | null,
  dbName: string = 'Bravo10R2_Demo_SQL',
  ragTelemetry?: RagTelemetry
): ChatMessage {
  const { command, query } = parseSlashCommand(input);
  const flow = resolveAgentFlow(input, attachedFile);
  const now = new Date();
  const timeStr = now.toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' });
  const id = 'msg-' + Date.now();
  const lower = (command ? command + ' ' + query : input).toLowerCase();

  // Luồng 2: /optimize (nhận code SQL thô của coder để tối ưu)
  if (flow === 'optimize') {
    const extracted = extractSqlForOptimization(query, attachedFile);
    if (!extracted) {
      return buildMissingSqlForOptimizeMessage(id, timeStr, 'Chế độ offline (Dữ liệu mẫu)');
    }
    const res = buildMockOptimizeResponse(id, timeStr, extracted.rawSql, extracted.userNote, attachedFile, extracted.targetRoutineName);
    if (ragTelemetry) {
      res.ragTelemetry = ragTelemetry;
      res.ragChunkCount = ragTelemetry.retrievedTableCount;
    }
    return res;
  }

  const isBravoErpDb = dbName.toLowerCase().includes('bravo') || (ragTelemetry && ragTelemetry.totalTablesInDb > 15);
  if (isBravoErpDb && flow === 'generate' && command !== '/tonkho' && command !== '/convert' && command !== '/diff' && command !== '/schema' && command !== '/explain') {
    const bravoResp = generateBravoDemoMockResponse(id, timeStr, command, lower, ragTelemetry);
    if (bravoResp) return bravoResp;
  }

  // Luồng 1: /tonkho (sinh trực tiếp bản tối ưu chuẩn BRAVO ngay từ đầu)
  if (command === '/tonkho' || lower.includes('tồn kho') || lower.includes('ton kho') || lower.includes('tồn đầu')) {
    const reasoningSteps: ReasoningStep[] = [
      { text: '[Luồng 1 · Sinh SQL] Xác định schema Bravo10R2_Demo_SQL: b20item, b30openinventory, b30accdocpurchase1, b30accdocsales1', status: 'done' },
      { text: 'Áp dụng Rule 1.7: Gom Tồn đầu + Phát sinh vào bảng tạm #DW bằng UNION ALL (không JOIN trực tiếp)', status: 'done' },
      { text: 'Áp dụng Rule 1.2, 1.3 & 1.6: Ép NUMERIC(18,2), ISNULL(..., 0), GROUP BY 1 trường itemid', status: 'done' }
    ];

    const sql = `IF OBJECT_ID('tempdb..#DW') IS NOT NULL DROP TABLE #DW;

SELECT itemid, quantity AS SL_Dau,
    CAST(0 AS NUMERIC(18, 2)) AS SL_Nhap,
    CAST(0 AS NUMERIC(18, 2)) AS SL_Xuat
INTO #DW
FROM dbo.b30openinventory
WHERE fiscalyear = N'2025' AND period = 1 AND warehouseid = (SELECT id FROM dbo.b20warehouse WHERE code = 'K01')

UNION ALL

SELECT itemid, CAST(0 AS NUMERIC(18, 2)), quantity, CAST(0 AS NUMERIC(18, 2))
FROM dbo.b30accdocpurchase1
WHERE isactive = 1 AND warehouseid = (SELECT id FROM dbo.b20warehouse WHERE code = 'K01')
    AND docdate >= '2025-01-01' AND docdate < '2025-02-01'

UNION ALL

SELECT itemid, CAST(0 AS NUMERIC(18, 2)), CAST(0 AS NUMERIC(18, 2)), quantity
FROM dbo.b30accdocsales1
WHERE isactive = 1 AND warehouseid = (SELECT id FROM dbo.b20warehouse WHERE code = 'K01')
    AND docdate >= '2025-01-01' AND docdate < '2025-02-01';

SELECT MAX(vt.code) AS Ma_Vt, MAX(vt.name) AS Ten_vt, MAX(vt.unit) AS Dvt,
    ISNULL(SUM(dw.SL_Dau), 0) AS Ton_Dau_SL,
    ISNULL(SUM(dw.SL_Nhap), 0) AS Nhap_SL,
    ISNULL(SUM(dw.SL_Xuat), 0) AS Xuat_SL,
    ISNULL(SUM(dw.SL_Dau + dw.SL_Nhap - dw.SL_Xuat), 0) AS Ton_Cuoi_SL
FROM #DW dw
INNER JOIN dbo.b20item vt ON dw.itemid = vt.id
GROUP BY dw.itemid
ORDER BY Ma_Vt;`;

    const result: QueryResult = {
      columns: ['Ma_Vt', 'Ten_vt', 'Dvt', 'Ton_Dau_SL', 'Nhap_SL', 'Xuat_SL', 'Ton_Cuoi_SL'],
      rowCount: 10,
      executionTimeSec: 0,
      status: 'success',
      sample: true,
      rows: [
        { Ma_Vt: 'BB-002', Ten_vt: 'Thùng carton 3 lớp 30x20x20 - Loại dày', Dvt: 'Cái', Ton_Dau_SL: 219, Nhap_SL: 0, Xuat_SL: 48, Ton_Cuoi_SL: 171 },
        { Ma_Vt: 'BB-005', Ten_vt: 'Thùng carton 3 lớp 30x20x20 - Loại in 2 màu', Dvt: 'Cái', Ton_Dau_SL: 312, Nhap_SL: 25, Xuat_SL: 57, Ton_Cuoi_SL: 280 },
        { Ma_Vt: 'BB-008', Ten_vt: 'Thùng carton 3 lớp 30x20x20 - Loại tiết kiệm', Dvt: 'Cái', Ton_Dau_SL: 405, Nhap_SL: 69, Xuat_SL: 0, Ton_Cuoi_SL: 474 },
        { Ma_Vt: 'BB-011', Ten_vt: 'Thùng carton 5 lớp 40x30x30 - Loại thường', Dvt: 'Cái', Ton_Dau_SL: 498, Nhap_SL: 34, Xuat_SL: 38, Ton_Cuoi_SL: 494 },
        { Ma_Vt: 'BB-014', Ten_vt: 'Thùng carton 5 lớp 40x30x30 - Loại in 1 màu', Dvt: 'Cái', Ton_Dau_SL: 291, Nhap_SL: 133, Xuat_SL: 49, Ton_Cuoi_SL: 375 },
        { Ma_Vt: 'BB-017', Ten_vt: 'Thùng carton 5 lớp 40x30x30 - Loại cao cấp', Dvt: 'Cái', Ton_Dau_SL: 384, Nhap_SL: 22, Xuat_SL: 51, Ton_Cuoi_SL: 355 },
        { Ma_Vt: 'BB-020', Ten_vt: 'Thùng carton 5 lớp 40x30x30 - Loại tái chế', Dvt: 'Cái', Ton_Dau_SL: 477, Nhap_SL: 110, Xuat_SL: 59, Ton_Cuoi_SL: 528 },
        { Ma_Vt: 'BB-023', Ten_vt: 'Túi PE 20x30 - Loại chống ẩm', Dvt: 'Kg', Ton_Dau_SL: 270, Nhap_SL: 111, Xuat_SL: 21, Ton_Cuoi_SL: 360 },
        { Ma_Vt: 'BB-026', Ten_vt: 'Túi PE 20x30 - Loại in 4 màu', Dvt: 'Kg', Ton_Dau_SL: 363, Nhap_SL: 75, Xuat_SL: 44, Ton_Cuoi_SL: 394 },
        { Ma_Vt: 'BB-029', Ten_vt: 'Túi PE 20x30 - Loại xuất khẩu', Dvt: 'Kg', Ton_Dau_SL: 456, Nhap_SL: 0, Xuat_SL: 52, Ton_Cuoi_SL: 404 }
      ]
    };

    return {
      id,
      role: 'agent',
      timestamp: timeStr,
      flowType: 'generate',
      content: 'Đã sinh trực tiếp câu lệnh T-SQL chuẩn tối ưu BRAVO cho báo cáo cân đối Nhập - Xuất - Tồn tháng 01/2025 tại Kho K01 (gom bảng tạm `#DW` + `UNION ALL` và Single-Pass `CASE WHEN` ngay từ đầu):',
      commandType: command || '/tonkho',
      ragChunkCount: 4,
      reasoningSteps,
      sql: formatBravoSql(sql),
      sqlTitle: 'Luồng 1 · Báo cáo Nhập - Xuất - Tồn T1/2025 (Kho K01)',
      result,
      providerUsed: 'Chế độ offline (Dữ liệu mẫu)',
      tips: 'Mẹo: Bấm Chạy để kiểm tra số liệu trực tiếp trên SQL Server hoặc dùng nút chuyển đổi sang PostgreSQL.'
    };
  }

  // /explain
  if (command === '/explain' || lower.includes('explain') || lower.includes('giải thích')) {
    const reasoningSteps: ReasoningStep[] = [
      { text: 'Trích xuất cấu trúc quan hệ giữa b20warehouse, b20item, b20customer, chứng từ mua bán và b30openinventory', status: 'done' },
      { text: 'Đọc ý nghĩa các cột phân loại (itemtype, customertype, isactive)', status: 'done' }
    ];

    return {
      id,
      role: 'agent',
      timestamp: timeStr,
      flowType: 'assist',
      content: `**Giải thích cấu trúc dữ liệu CSDL Bravo10R2_Demo_SQL theo chuẩn BRAVO ERP:**

1. **Nhập và xuất nằm ở hai cặp bảng riêng:**
   - \`b30accdocpurchase\` / \`b30accdocpurchase1\`: phiếu **nhập mua** (tiêu đề / chi tiết).
   - \`b30accdocsales\` / \`b30accdocsales1\`: phiếu **xuất bán** (tiêu đề / chi tiết).

2. **Phân loại đối tượng trong \`b20customer\`:**
   - \`customertype = 1\` (\`iscustomer = 1\`): **Khách hàng**.
   - \`customertype = 2\`: **Nhà cung cấp**.

3. **Phân loại vật tư \`b20item.itemtype\`:**
   - 1: Thép, 2: Điện, 3: Nhựa, 4: Bao bì, 5: Hóa chất

4. **Liên kết và trạng thái:**
   - Chi tiết nối tiêu đề qua cột \`stt\`; danh mục nối theo \`id\`.
   - \`isactive = 1\` là chứng từ, danh mục còn hiệu lực.`,
      commandType: '/explain',
      ragChunkCount: 3,
      reasoningSteps,
      providerUsed: 'Chế độ offline (Dữ liệu mẫu)',
      tips: 'Có thể gõ /query kèm yêu cầu lọc riêng phiếu nhập (b30accdocpurchase1) hoặc xuất (b30accdocsales1).'
    };
  }

  // /schema
  if (command === '/schema' || lower.includes('schema') || lower.includes('cấu trúc bảng')) {
    return {
      id,
      role: 'agent',
      timestamp: timeStr,
      flowType: 'assist',
      content: `**Tổng quan Schema cơ sở dữ liệu Bravo10R2_Demo_SQL:**

- **b20warehouse** (10 dòng): Danh mục kho (\`K01\` đến \`K10\`).
- **b20item** (401 dòng): Vật tư hàng hóa (\`itemtype = 1..5\`).
- **b20customer** (220 dòng): Khách hàng (\`customertype = 1\`) và nhà cung cấp (\`customertype = 2\`).
- **b30openinventory** (25.740 dòng): Tồn đầu từng kỳ theo kho và vật tư.
- **b30accdocpurchase / b30accdocpurchase1** (2.952 / 16.232 dòng): Phiếu nhập mua.
- **b30accdocsales / b30accdocsales1** (4.215 / 22.954 dòng): Phiếu xuất bán.`,
      commandType: '/schema',
      providerUsed: 'Chế độ offline (Dữ liệu mẫu)',
      tips: 'Mẹo: Click vào bất kỳ bảng nào trong Schema Browser bên trái để xem cấu trúc cột.'
    };
  }

  // /debug
  if (command === '/debug' || lower.includes('debug') || lower.includes('lỗi')) {
    return {
      id,
      role: 'agent',
      timestamp: timeStr,
      flowType: 'assist',
      content: `**Chẩn đoán các lỗi thường gặp:**

1. **Foreign Key Violation trên bảng chi tiết chứng từ:**
   - Thêm dòng có \`itemid\` chưa khai báo trong \`b20item\`, hoặc \`warehouseid\` chưa có trong \`b20warehouse\`.
   - Lưu ý cột khóa ngoại có giá trị mặc định 0: phải ghi rõ \`id\` hợp lệ hoặc \`NULL\`.

2. **Lỗi Msg 207 (Invalid column name):**
   - \`docno\`, \`description\`, \`totalamount\` chỉ có ở bảng tiêu đề, không có ở bảng chi tiết.

3. **Trùng số liệu khi nối tồn đầu với phát sinh:**
   - Không \`JOIN\` trực tiếp \`b30openinventory\` với bảng chi tiết; gom bằng \`UNION ALL\` vào bảng tạm.`,
      commandType: '/debug',
      providerUsed: 'Chế độ offline (Dữ liệu mẫu)',
      tips: 'Dán đoạn mã hoặc thông báo lỗi để được phân tích chi tiết.'
    };
  }

  // /convert
  if (command === '/convert' || lower.includes('convert') || lower.includes('chuyển đổi') || lower.includes('postgresql') || lower.includes('postgres')) {
    const reasoningSteps: ReasoningStep[] = [
      { text: 'Phân tích cú pháp: Phát hiện T-SQL (SQL Server)', status: 'done' },
      { text: 'Áp dụng bảng quy tắc chuyển đổi sang PostgreSQL', status: 'done' },
      { text: 'Kiểm tra tính tương đương logic', status: 'done' }
    ];

    const sql = `SELECT vt.code AS Ma_Vt, vt.name AS Ten_vt, COALESCE(SUM(d.quantity), 0) AS Xuat_SL
FROM public.b30accdocsales1 d
INNER JOIN public.b20item vt ON d.itemid = vt.id
WHERE d.isactive = TRUE
    AND d.docdate >= '2025-01-01' AND d.docdate < '2025-02-01'
GROUP BY vt.code, vt.name
ORDER BY Xuat_SL DESC
LIMIT 10;`;

    return {
      id,
      role: 'agent',
      timestamp: timeStr,
      flowType: 'convert',
      content: 'Đã chuyển đổi sang **PostgreSQL**:\n\n**Các thay đổi:** `ISNULL()` -> `COALESCE()`, `dbo.` -> `public.`, `TOP 10` -> `LIMIT 10`.',
      commandType: '/convert',
      ragChunkCount: 3,
      reasoningSteps,
      sql: formatBravoSql(sql),
      sqlTitle: 'PostgreSQL - Chuyển đổi từ T-SQL',
      sqlDialect: 'postgresql',
      providerUsed: 'Chế độ offline (Dữ liệu mẫu)',
      tips: 'Mẹo: Bấm nút chuyển đổi trên khối SQL để chuyển ngược lại sang T-SQL.'
    };
  }

  // /diff
  if (command === '/diff' || lower.includes('diff') || lower.includes('so sánh')) {
    const reasoningSteps: ReasoningStep[] = [
      { text: 'Trích xuất quy tắc BRAVO: Rule 1.7 (NXT & Temp Table), Rule 1.2 (GROUP BY 1 trường), Rule 1.6 (Kiểu dữ liệu)', status: 'done' },
      { text: 'Phân tích mã nguồn truy vấn thông thường (Anti-pattern)', status: 'done' },
      { text: 'So sánh hiệu năng và tính toàn vẹn dữ liệu với phiên bản tối ưu', status: 'done' }
    ];

    const content = `Dưới đây là bảng so sánh khác biệt (**Diff**) giữa cách viết thông thường và cách viết tối ưu theo chuẩn **BRAVO T-SQL**:

### 1. Bảng đối chiếu kỹ thuật (Before vs. After)

| Tiêu chí | Cách viết thông thường (Anti-pattern) | Cách viết chuẩn BRAVO (Optimized) |
| :--- | :--- | :--- |
| **Xử lý Tồn đầu & Phát sinh** | \`FULL OUTER JOIN\` hoặc \`LEFT JOIN\` trực tiếp \`b30openinventory\` với bảng chi tiết chứng từ. Dễ gây tích Descartes, nhân đôi số lượng tồn đầu khi có nhiều dòng phát sinh. | Gom dữ liệu bằng **\`UNION ALL\`** vào bảng tạm **\`#DW\`**, không JOIN trực tiếp 2 bảng gốc số dư và phát sinh (Rule 1.7). |
| **GROUP BY** | Gom nhóm nhiều trường: \`GROUP BY o.itemid, vt.name, vt.unit\` (so sánh chuỗi dài gây chậm). | **\`GROUP BY\`** duy nhất 1 trường **\`itemid\`** trên bảng tạm số liệu (Rule 1.2), sau đó mới JOIN \`b20item\` lấy tên hiển thị. |
| **Kiểu dữ liệu UNION** | Để kiểu ngầm định (\`0 AS Sl_Nhap\`), dễ ép kiểu thành \`INT\` dẫn đến mất phần thập phân (Rule 1.6). | Ép kiểu rõ ràng: \`CAST(0 AS NUMERIC(18, 2))\` đảm bảo đồng nhất kiểu dữ liệu. |
| **Quản lý Bảng tạm** | Tạo bảng hoặc CTE lồng nhau không dọn dẹp bộ nhớ. | Luôn có \`IF OBJECT_ID('tempdb..#...') IS NOT NULL DROP TABLE\` trước khi tạo (Rule 1.9 Idempotent). |

### 2. Đánh giá hiệu năng thực tế
- Chi phí quét bảng: Giảm từ 3 lượt scan độc lập xuống 1 lượt quét tập trung.
- Thời gian thực thi: Giảm 40% - 50% trên tập dữ liệu lớn của Bravo10R2_Demo_SQL.
`;

    return {
      id,
      role: 'agent',
      timestamp: timeStr,
      flowType: 'assist',
      content,
      commandType: '/diff',
      ragChunkCount: 5,
      reasoningSteps,
      providerUsed: 'Chế độ offline (Dữ liệu mẫu)',
      tips: 'Mẹo: Có thể dùng nút chuyển đổi để chuyển sang PostgreSQL tương đương.'
    };
  }

  // Không có mẫu phù hợp: nói rõ, không trả một câu lệnh không liên quan.
  return {
    id,
    role: 'agent',
    timestamp: timeStr,
    flowType: flow,
    content: 'Chế độ offline chỉ có sẵn vài câu mẫu và không có mẫu cho yêu cầu này. Hãy chọn một mô hình AI trong phần cấu hình rồi gửi lại.',
    providerUsed: 'Chế độ offline (Dữ liệu mẫu)'
  };
}
export async function executeAgentQuery(
  input: string,
  aiConfig: AiConfig,
  history: { role: string; content: string }[] = [],
  customTables?: TableSchema[],
  customRels?: TableRelationship[],
  dbName: string = 'Bravo10R2_Demo_SQL',
  attachedFile?: AttachedFile | null,
  rules?: KnowledgeRule[],
  ragConfig?: RagConfig
): Promise<ChatMessage> {
  const { command, query } = parseSlashCommand(input);
  const flow = resolveAgentFlow(input, attachedFile);
  const now = new Date();
  const timeStr = now.toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' });
  const id = 'msg-' + Date.now();

  const sourceTables = customTables && customTables.length > 0 ? customTables : TABLES_SCHEMA;
  const sourceRels = customRels && customRels.length > 0 ? customRels : RELATIONSHIPS;

  if (aiConfig.provider === 'mock') {
    const ragRes = await retrieveRelevantSchemaContext(sourceTables, sourceRels, dbName, input, ragConfig);
    return generateMockResponse(input, attachedFile, dbName, ragRes.telemetry);
  }

  // Luồng chuyển đổi cú pháp 2 chiều (/convert)
  if (flow === 'convert') {
    try {
      const sqlSource = attachedFile?.content || query;
      if (!sqlSource.trim()) {
        return {
          id, role: 'agent', timestamp: timeStr, flowType: 'convert',
          content: 'Vui lòng cung cấp code SQL cần chuyển đổi qua lệnh /convert hoặc đính kèm file .sql.',
          commandType: '/convert',
          providerUsed: aiConfig.provider
        };
      }

      const detectedDialect = detectSqlDialect(sqlSource);
      const direction = detectedDialect === 'tsql' ? 'tsql-to-pg' : 'pg-to-tsql';
      const convRes = await dispatchConversionRequest(aiConfig, sqlSource, direction);

      return {
        id, role: 'agent', timestamp: timeStr, flowType: 'convert',
        content: convRes.fullText,
        commandType: '/convert',
        ragChunkCount: 3,
        reasoningSteps: convRes.reasoningSteps,
        sql: convRes.convertedSql,
        sqlTitle: `${convRes.targetDialect === 'postgresql' ? 'PostgreSQL' : 'T-SQL'} - Chuyển đổi bởi ${convRes.providerLabel}`,
        sqlDialect: convRes.targetDialect,
        providerUsed: convRes.providerLabel,
        attachedFile,
        tips: `Mẹo: Bấm nút chuyển đổi trên khối SQL để chuyển ngược lại sang ${detectedDialect === 'tsql' ? 'T-SQL' : 'PostgreSQL'}.`
      };
    } catch (err: any) {
      return buildAiErrorMessage(id, timeStr, aiConfig.provider, flow, err);
    }
  }

  // Luồng 2: Tối ưu hóa mã SQL thô có sẵn của lập trình viên (/optimize hoặc file + ý định tối ưu)
  if (flow === 'optimize') {
    const extracted = extractSqlForOptimization(query, attachedFile, history);
    if (!extracted) {
      return buildMissingSqlForOptimizeMessage(id, timeStr, aiConfig.provider);
    }

    try {
      const optRes = await dispatchOptimizationRequest(
        aiConfig,
        extracted.rawSql,
        extracted.userNote,
        history,
        customTables,
        customRels,
        dbName,
        attachedFile ?? undefined,
        rules,
        extracted.targetRoutineName,
        ragConfig
      );

      // Không dựng bảng "kết quả" giả: câu lệnh chưa chạy thì không có kết quả (chỉ có kết quả thật từ SQL Server).
      return {
        id,
        role: 'agent',
        timestamp: timeStr,
        flowType: 'optimize',
        content: optRes.text,
        commandType: command || '/optimize',
        ragChunkCount: optRes.ragTelemetry?.retrievedTableCount || 5,
        ragTelemetry: optRes.ragTelemetry,
        reasoningSteps: optRes.reasoningSteps,
        sql: optRes.sql,
        sqlTitle: extracted.targetRoutineName
          ? `Luồng 2 · Tối ưu ${extracted.targetRoutineName} (${optRes.providerLabel})`
          : `Luồng 2 · Tối ưu bởi ${optRes.providerLabel}`,
        providerUsed: optRes.providerLabel,
        attachedFile,
        targetRoutineName: extracted.targetRoutineName,
        tips: 'Mẹo: Bấm Lưu vào file (Smart Patch) để vá đoạn code đã tối ưu vào đúng vị trí trong file gốc.'
      };
    } catch (err: any) {
      return buildAiErrorMessage(id, timeStr, aiConfig.provider, flow, err);
    }
  }

  // Luồng 1 (Sinh SQL mới chuẩn tối ưu ngay từ đầu) & Assist (/explain, /debug, /diff, /schema)
  const detectedTarget = attachedFile?.content ? detectTargetRoutineInFile(input, attachedFile.content) : null;
  try {
    const aiRes = await dispatchAiRequest(
      aiConfig,
      input,
      history,
      customTables,
      customRels,
      dbName,
      attachedFile ?? undefined,
      rules,
      ragConfig
    );

    // Không dựng bảng kết quả giả: kết quả chỉ xuất hiện khi SQL Server thật sự chạy xong.
    return {
      id,
      role: 'agent',
      timestamp: timeStr,
      flowType: flow,
      content: aiRes.text,
      commandType: command || undefined,
      ragChunkCount: aiRes.ragTelemetry?.retrievedTableCount || 5,
      ragTelemetry: aiRes.ragTelemetry,
      reasoningSteps: aiRes.reasoningSteps,
      sql: aiRes.sql,
      sqlTitle: `${flow === 'generate' ? 'Luồng 1 · ' : ''}T-SQL Generated by ${aiRes.providerLabel}`,
      providerUsed: aiRes.providerLabel,
      attachedFile,
      targetRoutineName: detectedTarget?.name,
      tips: `Mẹo: Có thể sao chép câu lệnh này để chạy trực tiếp trên database ${dbName}.`
    };
  } catch (err: any) {
    return buildAiErrorMessage(id, timeStr, aiConfig.provider, flow, err);
  }
}
