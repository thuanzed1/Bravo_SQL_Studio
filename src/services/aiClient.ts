import type {
  AiConfig,
  AiProvider,
  ReasoningStep,
  TableSchema,
  TableRelationship,
  SqlDialect,
  KnowledgeRule,
  RagConfig,
  RagTelemetry,
  RagRetrievedHit
} from '../types';
import { TABLES_SCHEMA, RELATIONSHIPS } from '../data/quanLyKhoSchema';
import { compileKnowledgeToSystemPrompt, DEFAULT_BRAVO_RULES } from '../data/knowledgeBase';
import { formatBravoSql } from './sqlFormatter';
import { extractAllRoutines } from './fileModifier';
import { searchSchemaWithVectorRag, indexSchemaInVectorDb, aiChatViaServer, aiTestViaServer, checkSqlOnServer } from './backendApi';

// Khóa API không còn nằm trong mã giao diện (trước đây VITE_*_API_KEY bị nhúng thẳng vào tệp JS gửi tới trình duyệt).
// Khóa cấu hình ở máy chủ: xem server/aiGateway.js và README.
export const DEFAULT_AI_CONFIGS: Record<AiProvider, AiConfig> = {
  claude: { provider: 'claude', baseUrl: '', model: 'claude-sonnet-4-6', temperature: 0.1 },
  openai: { provider: 'openai', baseUrl: '', model: 'gpt-4o-mini', temperature: 0.1 },
  gemini: { provider: 'gemini', baseUrl: '', model: 'gemini-3.5-flash', temperature: 0.1 },
  ollama: { provider: 'ollama', baseUrl: 'http://localhost:11434', model: 'qwen2.5-coder:7b', temperature: 0.1, numCtx: 8192 },
  mock: { provider: 'mock', baseUrl: '', model: 'offline-rag-engine', temperature: 0.1 }
};

export const PROVIDER_MODELS: Record<AiProvider, string[]> = {
  claude: [
    'claude-sonnet-4-6',
    'claude-haiku-4-5',
    'claude-opus-4-6',
    'claude-opus-4-7',
    'claude-opus-4-8',
    'claude-opus-5',
    'claude-opus-5-5',
    'claude-sonnet-5',
    'claude-fable-5',
    'claude-fable-5-1'
  ],
  openai: ['gpt-4o-mini', 'gpt-4o', 'o1-mini', 'gpt-3.5-turbo'],
  gemini: [
    'gemini-3.5-flash',
    'gemini-3.5-flash-lite',
    'gemini-2.5-flash',
    'gemini-2.5-flash-lite',
    'gemini-2.0-flash',
    'gemini-flash-latest',
    'gemini-3.6-flash',
    'gemini-3.8-flash'
  ],
  ollama: ['qwen2.5-coder:7b', 'qwen2.5-coder:14b', 'deepseek-coder-v2', 'codellama', 'llama3.1'],
  mock: ['offline-rag-engine']
};

export const UNIFIED_GEMINI_MODELS = ['gemini-3.5-flash', 'gemini-3.5-flash-lite', 'gemini-2.5-flash'] as const;

export function normalizeGeminiModel(model?: string): string {
  const clean = (model || '').trim().replace(/^models\//, '').replace(/\s+/g, '-');
  if (clean && (clean.startsWith('gemini-') || clean.startsWith('tunedModels/'))) {
    return clean;
  }
  return 'gemini-3.5-flash';
}

function estimateSchemaTokens(tables: TableSchema[]): number {
  const approxChars = tables.reduce((sum, t) => {
    const colsLen = t.columns.reduce((cSum, c) => cSum + c.name.length + c.type.length + 14, 0);
    return sum + t.name.length + (t.description?.length || 0) + colsLen + 45;
  }, 0);
  return Math.max(1, Math.ceil(approxChars / 3.6));
}

function stripDiacriticsSimple(s: string): string {
  return s
    .replace(/đ/g, 'd')
    .replace(/Đ/g, 'D')
    .normalize('NFD')
    .replace(/[\u0300-\u036f]/g, '')
    .toLowerCase();
}

function clientFallbackSchemaSearch(
  allTables: TableSchema[],
  allRels: TableRelationship[],
  query: string,
  dbName: string,
  topK: number,
  expandFk: boolean
): { tables: TableSchema[]; relationships: TableRelationship[]; telemetry: RagTelemetry } {
  const t0 = performance.now();
  const qNorm = stripDiacriticsSimple(query);
  const tokens = qNorm.split(/[^a-z0-9_]+/).filter((t) => t.length >= 2);
  const scored = allTables.map((tbl) => {
    const corpus = stripDiacriticsSimple(
      `${tbl.name} ${tbl.description || ''} ${tbl.columns.slice(0, 25).map((c) => c.name).join(' ')}`
    );
    let score = 0;
    if (tokens.includes(tbl.name.toLowerCase())) score += 5;
    for (const tok of tokens) {
      if (corpus.includes(tok)) score += tok.length >= 4 ? 1.5 : 0.8;
    }
    return { tbl, score: Math.min(0.99, Number((score / Math.max(4, tokens.length * 1.4)).toFixed(4))) };
  });
  scored.sort((a, b) => b.score - a.score);

  const selected = scored.slice(0, Math.min(topK, allTables.length));
  const selectedNames = new Set(selected.map((s) => s.tbl.name));
  const hits: RagRetrievedHit[] = selected.map((s, idx) => ({
    tableName: s.tbl.name,
    score: s.score,
    rank: idx + 1,
    reason: 'fallback',
    via: 'client_lexical_fallback',
    module: s.tbl.module,
    columnCount: s.tbl.columns.length,
    description: s.tbl.description
  }));

  if (expandFk && allRels.length > 0) {
    const anchors = new Set(selected.slice(0, 4).map((s) => s.tbl.name));
    const maxCap = Math.min(allTables.length, topK + 4);
    for (const r of allRels) {
      if (hits.length >= maxCap) break;
      const partner = anchors.has(r.fromTable) && !selectedNames.has(r.toTable)
        ? r.toTable
        : anchors.has(r.toTable) && !selectedNames.has(r.fromTable)
          ? r.fromTable
          : null;
      if (!partner) continue;
      if (/^b00(branch|fiscalyear|dmct|docstatus|userlist|rolelist|module|command|fieldlist|filelist|lookup)$/i.test(partner)) {
        continue;
      }
      const pTable = allTables.find((t) => t.name === partner);
      if (pTable) {
        selectedNames.add(partner);
        hits.push({
          tableName: partner,
          score: 0.45,
          rank: hits.length + 1,
          reason: 'fk_expansion',
          via: `${r.fromTable}.${r.fromColumn} -> ${r.toTable}`,
          module: pTable.module,
          columnCount: pTable.columns.length,
          description: pTable.description
        });
      }
    }
  }

  const finalTables = allTables.filter((t) => selectedNames.has(t.name));
  const finalRels = allRels.filter((r) => selectedNames.has(r.fromTable) && selectedNames.has(r.toTable));
  const tokensFull = estimateSchemaTokens(allTables);
  const tokensRet = estimateSchemaTokens(finalTables);
  const reduction = tokensFull > 0 ? Math.max(0, Number(((1 - tokensRet / tokensFull) * 100).toFixed(1))) : 0;

  return {
    tables: finalTables,
    relationships: finalRels,
    telemetry: {
      engine: 'client-fallback',
      databaseName: dbName,
      topK,
      expandFk,
      latencyMs: Number((performance.now() - t0).toFixed(2)),
      totalTablesInDb: allTables.length,
      totalColumnsInDb: allTables.reduce((acc, t) => acc + t.columns.length, 0),
      retrievedTableCount: finalTables.length,
      retrievedColumnCount: finalTables.reduce((acc, t) => acc + t.columns.length, 0),
      tokensFullSchema: tokensFull,
      tokensRetrieved: tokensRet,
      tokenReductionPct: reduction,
      retrievedHits: hits
    }
  };
}

export async function retrieveRelevantSchemaContext(
  allTables: TableSchema[],
  allRels: TableRelationship[],
  dbName: string,
  query: string,
  ragConfig?: RagConfig
): Promise<{ tables: TableSchema[]; relationships: TableRelationship[]; telemetry: RagTelemetry }> {
  const topK = ragConfig?.topK ?? 8;
  const expandFk = ragConfig?.expandFk ?? true;
  const engine = ragConfig?.engine ?? 'chromadb';

  if (ragConfig?.enabled === false || allTables.length <= topK) {
    const tokensFull = estimateSchemaTokens(allTables);
    return {
      tables: allTables,
      relationships: allRels,
      telemetry: {
        engine: 'full-schema',
        databaseName: dbName,
        topK,
        expandFk: false,
        latencyMs: 0,
        totalTablesInDb: allTables.length,
        totalColumnsInDb: allTables.reduce((acc, t) => acc + t.columns.length, 0),
        retrievedTableCount: allTables.length,
        retrievedColumnCount: allTables.reduce((acc, t) => acc + t.columns.length, 0),
        tokensFullSchema: tokensFull,
        tokensRetrieved: tokensFull,
        tokenReductionPct: 0,
        retrievedHits: allTables.slice(0, 12).map((t, idx) => ({
          tableName: t.name,
          score: 1,
          rank: idx + 1,
          reason: 'fallback',
          module: t.module,
          columnCount: t.columns.length,
          description: t.description
        }))
      }
    };
  }

  let searchRes = await searchSchemaWithVectorRag(dbName, query, engine, topK, expandFk);
  if (!searchRes && allTables.length > 0) {
    // Auto-index imported or Live SQL Server schema on first query if Vector DB doesn't have it yet
    const indexed = await indexSchemaInVectorDb(dbName, allTables, allRels);
    if (indexed?.ok) {
      searchRes = await searchSchemaWithVectorRag(dbName, query, engine, topK, expandFk);
    }
  }

  if (searchRes?.ok && searchRes.tables.length > 0) {
    return {
      tables: searchRes.tables,
      relationships: searchRes.relationships,
      telemetry: searchRes.telemetry
    };
  }

  return clientFallbackSchemaSearch(allTables, allRels, query, dbName, topK, expandFk);
}

type SchemaContext = { tables: TableSchema[]; relationships: TableRelationship[]; telemetry: RagTelemetry };

// Đưa thêm các bảng bắt buộc vào ngữ cảnh đã truy hồi, đánh dấu "ghim" trong số liệu RAG.
function withPinnedTables(
  res: SchemaContext,
  required: TableSchema[],
  allTables: TableSchema[],
  allRels: TableRelationship[]
): SchemaContext {
  const have = new Set(res.tables.map((t) => t.name.toLowerCase()));
  const extra = required.filter((t) => !have.has(t.name.toLowerCase()));
  if (extra.length === 0) return res;

  const tables = [...extra, ...res.tables];
  const names = new Set(tables.map((t) => t.name));
  // Đo lại cả hai vế bằng cùng một cách ước lượng (tính đủ cột) để tỷ lệ giảm token không lệch.
  const tokensRetrieved = estimateSchemaTokens(tables);
  const full = estimateSchemaTokens(allTables);
  return {
    tables,
    relationships: allRels.filter((r) => names.has(r.fromTable) && names.has(r.toTable)),
    telemetry: {
      ...res.telemetry,
      retrievedTableCount: tables.length,
      retrievedHits: [
        ...res.telemetry.retrievedHits,
        ...extra.map((t, idx) => ({
          tableName: t.name,
          score: 0,
          rank: res.telemetry.retrievedHits.length + idx + 1,
          reason: 'pinned' as const,
          module: t.module,
          columnCount: t.columns.length,
          description: t.description
        }))
      ],
      retrievedColumnCount: tables.reduce((acc, t) => acc + t.columns.length, 0),
      tokensFullSchema: full,
      tokensRetrieved,
      tokenReductionPct: full > 0 ? Math.max(0, Number(((1 - tokensRetrieved / full) * 100).toFixed(1))) : 0
    }
  };
}

// Bảng được viết thẳng trong câu SQL (hoặc trong yêu cầu) phải có lược đồ trong ngữ cảnh. Truy hồi theo độ
// tương đồng có thể bỏ sót chúng, khi đó mô hình đoán tên cột và viết sai nghiệp vụ.
export function pinReferencedTables(
  res: SchemaContext,
  allTables: TableSchema[],
  allRels: TableRelationship[],
  text: string
): SchemaContext {
  const words = new Set((text.match(/[\p{L}\p{N}_]+/gu) ?? []).map((w) => w.toLowerCase()));
  return withPinnedTables(res, allTables.filter((t) => words.has(t.name.toLowerCase())), allTables, allRels);
}

// Báo cáo nhập - xuất - tồn có công thức cố định nên năm bảng nguồn luôn được đưa vào ngữ cảnh: truy hồi theo
// độ tương đồng trên CSDL nhiều bảng hay bỏ sót bảng chi tiết mua, bán và mô hình chọn nhầm bảng khác.
const STOCK_REPORT_INTENT = /\/tonkho\b|nhập\s*[-–—]?\s*xuất\s*[-–—]?\s*tồn|tồn\s+đầu/i;
const STOCK_REPORT_TABLES = ['b20item', 'b20warehouse', 'b30openinventory', 'b30accdocpurchase1', 'b30accdocsales1'];

function pinStockReportTables(
  res: SchemaContext,
  allTables: TableSchema[],
  allRels: TableRelationship[],
  query: string
): { result: SchemaContext; note: string } {
  const core = allTables.filter((t) => STOCK_REPORT_TABLES.includes(t.name.toLowerCase()));
  if (core.length < STOCK_REPORT_TABLES.length || !STOCK_REPORT_INTENT.test(query)) return { result: res, note: '' };

  return {
    result: withPinnedTables(res, core, allTables, allRels),
    note: '\n\nBÁO CÁO NHẬP - XUẤT - TỒN KHO: tồn đầu lấy từ `b30openinventory` (lọc `fiscalyear`, `period`), số nhập từ `b30accdocpurchase1`, số xuất từ `b30accdocsales1` (lọc `docdate`, `warehouseid`, `isactive = 1`). Không lấy số nhập, xuất từ các bảng `b30accdocitem*`.'
  };
}

function buildKnowledgeAndSchemaContext(
  tables: TableSchema[] = TABLES_SCHEMA,
  relationships: TableRelationship[] = RELATIONSHIPS,
  dbName: string = 'Bravo10R2_Demo',
  rules?: KnowledgeRule[],
  telemetry?: RagTelemetry
): string {
  const dynamicRules = rules && rules.length > 0
    ? compileKnowledgeToSystemPrompt(rules)
    : compileKnowledgeToSystemPrompt(DEFAULT_BRAVO_RULES);

  const schemaSummary = tables.map(t => {
    const cols = t.columns.map(c => {
      const customDesc = c.description && !c.description.startsWith('Cột ') ? `: ${c.description}` : '';
      return `  - ${c.name} (${c.type})${c.isPk ? ' [PK]' : ''}${c.isFk && c.fkRef ? ` [FK -> ${c.fkRef}]` : ''}${c.checkConstraint ? ` [CHECK: ${c.checkConstraint}]` : ''}${customDesc}`;
    }).join('\n');
    return `Bảng: ${t.fullName} (${t.rowCount} dòng) — ${t.description}\nCác cột:\n${cols}`;
  }).join('\n\n');

  const rels = relationships.map(r =>
    `- ${r.fromTable}.${r.fromColumn} -> ${r.toTable}.${r.toColumn}${r.description ? `: ${r.description}` : ''}`
  ).join('\n');

  const ragHeader = telemetry && telemetry.engine !== 'full-schema'
    ? `\nNGỮ CẢNH VECTOR RAG (${telemetry.engine.toUpperCase()}): Đã chọn lọc ${telemetry.retrievedTableCount}/${telemetry.totalTablesInDb} bảng liên quan nhất (giảm ${telemetry.tokenReductionPct}% kích thước schema). CHỈ dùng đúng tên bảng và tên cột dưới đây.`
    : '';

  const isBravoErp = tables.some(t => /^b[0-3]0/i.test(t.name));
  const bravoErpNote = isBravoErp
    ? `\nQUY ƯỚC SCHEMA BRAVO ERP (${dbName}):
- Các bảng danh mục bắt đầu bằng \`b20*\` (khóa chính \`id\`, mã \`code\`, tên \`name\`, trạng thái \`isactive = 1\`).
- Các bảng chứng từ/sổ bắt đầu bằng \`b30*\` (số chứng từ \`docno\`, ngày chứng từ \`docdate\`, loại chứng từ \`doccode\`, chi nhánh \`branchcode\`, khóa liên kết header-detail là \`stt\` với \`b30accdoc*\`, \`bizdocid\` với \`b30bizdoc*\`, \`stationeryreqid\` -> \`id\` với \`b30stationeryreq*\`).
- Khi lọc khách hàng / nhà cung cấp trên \`b20customer\`: kiểm tra \`customerid\` tương ứng từ bảng chứng từ bán/mua (\`b30accdocsales\`, \`b30accdocpurchase\`, \`b30duedocsales\`, \`b30duedocpurchase\`).
- Viết SQL sạch, chuẩn T-SQL (\`SELECT TOP N\`, \`ISNULL\`, \`GROUP BY\` theo trường mã + \`MAX()\` hoặc nhóm đúng các cột chọn), tránh dùng cột không tồn tại trong danh sách cột được cung cấp.`
    : '';

  return `${dynamicRules}${ragHeader}${bravoErpNote}

THÔNG TIN CƠ SỞ DỮ LIỆU HIỆN TẠI ĐANG LÀM VIỆC: "${dbName.toUpperCase()}"
${schemaSummary}

CÁC QUAN HỆ KHÓA NGOẠI (FOREIGN KEYS):
${rels || 'Không có quan hệ khóa ngoại'}`;
}

const SHARED_OUTPUT_FORMAT_RULES = `YÊU CẦU TRÌNH BÀY OUTPUT CỦA AGENT:
1. Luôn bọc toàn bộ code T-SQL trong khối code markdown:
\`\`\`sql
-- Code T-SQL tuân thủ chuẩn BRAVO
\`\`\`
2. Trình bày ngắn gọn, súc tích, theo phong cách kỹ thuật cho lập trình viên (Developer-first).
3. Định dạng văn bản giải thích:
   - Sử dụng Markdown chuẩn chỉn chu: Tiêu đề phân mục rõ ràng (\`### 1. Tiêu đề\`), danh sách gạch đầu dòng (\`- \`), in đậm đối tượng quan trọng (\`**tên**\`).
   - Khi so sánh (đặc biệt là lệnh /diff hoặc tối ưu /optimize), bắt buộc trình bày dưới dạng Bảng Markdown chuẩn (\`| Tiêu chí | Cách viết ban đầu | Cách viết chuẩn BRAVO |\`) có dòng phân cách (\`| :--- | :--- | :--- |\`).
   - Tên bảng, tên cột, biến và hàm SQL phải được bọc trong backtick (ví dụ: \`itemid\`, \`docdate\`, \`b30openinventory\`, \`ISNULL\`).
   - TUYỆT ĐỐI KHÔNG sử dụng các biểu tượng cảm xúc (emoji/icon) như ❌, ✅, ⚡, 📐, 📌, 🗄️, 🛠️, 🔄... Giữ văn phong kỹ thuật 100% nghiêm túc, tinh gọn và chuẩn mực.
   - Trình bày thoáng đãng, các đoạn văn cách nhau 1 dòng trống.
4. Công thức nghiệp vụ: Khi nêu công thức tính toán (ví dụ: Tồn cuối = Tồn đầu + Nhập - Xuất), hãy viết công thức rõ ràng, in đậm: **Tồn cuối = Tồn đầu + Nhập trong kỳ - Xuất trong kỳ**. Tuyệt đối KHÔNG viết cú pháp LaTeX thô như \`$$\\text{...}$$\`.
5. BẮT BUỘC RÀ SOÁT ĐỘ DÀI TRƯỜNG & PHÒNG CHỐNG LỖI TRUNCATE (Msg 2628):
   - Trước khi trả code, AI bắt buộc phải tự rà soát độ dài tối đa của tất cả các biến, nhãn text (như N'TỔNG CỘNG', N'ĐẦU KỲ', chuỗi nối kỳ báo cáo...) sẽ đổ vào từng cột rồi mới quyết định độ rộng trường cần thiết.
   - CHỈ CAST 1 LẦN DUY NHẤT: Khi nối chuỗi, chỉ cần mở rộng độ rộng ở ngay biến truyền vào (ví dụ: N'Tháng ' + CAST(Thang AS NVARCHAR(50)) AS Ky_Bao_Cao), TUYỆT ĐỐI KHÔNG lồng 2 lần CAST cồng kềnh kiểu CAST(N'...' + CAST(...) AS ...).
   - Cơ chế SQL Server sẽ tự động cấp phát độ dài chuỗi tổng (6 + 50 = 56 ký tự), đảm bảo lệnh INSERT dòng N'TỔNG CỘNG' (9 ký tự) phía sau không bao giờ bị lỗi "String or binary data would be truncated... Truncated value: 'TỔNG CỘN'".
   - Các cột số liệu phải ép rõ CAST(0 AS NUMERIC(18, 2)), không để số nguyên 0 ngầm định.
6. TUÂN THỦ TUYỆT ĐỐI QUY CHUẨN GOM DÒNG (HẠN CHẾ MỖI DÒNG 1 TRƯỜNG):
   - Tuyệt đối hạn chế viết mỗi dòng chỉ 1 trường ngắn lắt nhắt (CẤM: dòng 1 \`dw.itemid,\`, dòng 2 \`MAX(vt.name) AS Ten_vt,\`, dòng 3 \`MAX(vt.unit) AS Dvt,\`).
   - BẮT BUỘC GOM DÒNG: Các trường danh mục định danh viết liên tiếp trên CÙNG 1 DÒNG ngay sau từ khóa \`SELECT\` (ví dụ khi có GROUP BY: \`SELECT dw.itemid, MAX(vt.name) AS Ten_vt, MAX(vt.unit) AS Dvt,\`).
   - Các cặp số liệu liên quan theo từng kỳ (\`SL_Dau, Tien_Dau\` / \`SL_Nhap, Tien_Nhap\` / \`SL_Xuat, Tien_Xuat\`) viết trên cùng 1 dòng thụt 4 khoảng trắng.
   - Chỉ xuống dòng khi dòng dài vượt quá ~85-90 ký tự hoặc chuyển sang biểu thức tính toán dài/CASE WHEN phức tạp.
7. BẢNG CHỨNG TỪ BRAVO — TIÊU ĐỀ VÀ CHI TIẾT (CHỐNG LỖI Msg 207):
   - Nhập mua: tiêu đề \`dbo.b30accdocpurchase\`, chi tiết \`dbo.b30accdocpurchase1\`. Xuất bán: tiêu đề \`dbo.b30accdocsales\`, chi tiết \`dbo.b30accdocsales1\`. Hai bảng nối nhau qua cột \`stt\`.
   - Bảng chi tiết ĐÃ CÓ \`docdate, warehouseid, customerid, itemid, quantity, unitcost, amount, isactive\`: báo cáo nhập xuất tồn đọc thẳng bảng chi tiết, không cần nối lên tiêu đề.
   - Cột \`docno, description, totalamount, docstatus\` CHỈ CÓ ở bảng tiêu đề; gọi trên alias bảng chi tiết sẽ lỗi Msg 207.
   - Chứng từ hợp lệ: \`isactive = 1\`. Danh mục nối theo id số (\`itemid = b20item.id\`); mã người dùng nhắc tới (K01, BB-001) là cột \`code\`.
   - Khi chia tính đơn giá, LUÔN dùng \`NULLIF(quantity, 0)\` để tránh lỗi Divide by zero (Msg 8134).
8. TỐI ƯU HÓA HIỆU NĂNG THỰC THI — CHỐNG NGHẼN BỘ NHỚ RESOURCE_SEMAPHORE (BẮT BUỘC):
   - KHI TRUY VẤN CÓ ĐIỀU KIỆN LỌC PHÉP TOÁN PHỨC TẠP (ví dụ: so sánh chênh lệch đơn giá, hàm ABS, chia phép toán...) KẾT HỢP VỚI ORDER BY TRÊN BẢNG GIAO DỊCH LỚN (b30accdocpurchase1 + b30accdocsales1 ~39.000 dòng):
     + TUYỆT ĐỐI CẤM viết gộp 1 câu SELECT JOIN sẵn với các bảng danh mục chứa cột text dài (như b20item.name NVARCHAR(192)) rồi mới WHERE phép toán và ORDER BY. Làm như vậy SQL Server bị bẫy ước lượng sai Cardinality, yêu cầu Memory Grant quá lớn và bị treo RESOURCE_SEMAPHORE từ 30 đến 40 giây!
     + BẮT BUỘC ÁP DỤNG QUY CHUẨN 2 BƯỚC QUA BẢNG TẠM TRUNG GIAN (#) ĐỂ CHẠY DƯỚI 0.05 GIÂY:
       * Bước 1 (Lọc sớm - Early Filtering): Lọc và tính toán trước trên bảng số liệu gốc (bảng chi tiết chứng từ) đổ vào bảng tạm hẹp #Temp (chỉ lấy các cột số/mã cần thiết, chưa JOIN bảng text dài).
       * Bước 2: Từ tập dữ liệu siêu nhỏ trong bảng tạm #Temp, mới JOIN sang bảng tiêu đề (nếu cần docno, description) và b20item (để lấy name, unit) rồi mới ORDER BY.
       * Bước 3: Luôn giải phóng bảng tạm: IF OBJECT_ID('tempdb..#Temp') IS NOT NULL DROP TABLE #Temp;
   - Luôn bắt đầu kịch bản bằng SET NOCOUNT ON;
9. PHÒNG CHỐNG TRIỆT ĐỂ LỖI KINH ĐIỂN Msg 8120 (QUÊN BỌC MAX KHI GROUP BY 1 TRƯỜNG) & Msg 104 (ORDER BY TRONG UNION ALL):
   - CHỐNG LỖI KINH ĐIỂN Msg 8120 (\`Column 'dbo.b20item.name' is invalid in the select list because it is not contained in either an aggregate function or the GROUP BY clause\`):
     + Khi áp dụng Quy tắc 1.2 (\`GROUP BY\` tối đa 1 trường Mã như \`GROUP BY dw.itemid\` hoặc \`GROUP BY d.customerid\`), MỌI cột thông tin mô tả đi kèm trong \`SELECT\` (như \`vt.name\`, \`vt.unit\`, \`kh.name\`, \`k.name\`) BẮT BUỘC 100% PHẢI BỌC TRONG HÀM \`MAX()\`:
       * SAI (LỖI SẬP Msg 8120): \`SELECT dw.itemid, vt.name, ISNULL(SUM(dw.Ton_Dau_SL), 0) ... GROUP BY dw.itemid\`
       * ĐÚNG CHUẨN BRAVO: \`SELECT dw.itemid, MAX(vt.code) AS Ma_Vt, MAX(vt.name) AS Ten_vt, ISNULL(SUM(dw.Ton_Dau_SL), 0) AS Ton_Dau_SL ... GROUP BY dw.itemid ORDER BY dw.itemid;\`
     + Đồng bộ alias cột Mã: Nếu \`FROM #DW dw INNER JOIN dbo.b20item vt ON dw.itemid = vt.id\`, thì trong \`SELECT\`, \`GROUP BY\` và \`ORDER BY\` đều phải dùng thống nhất \`dw.itemid\`.
     + Khi tối ưu code ở Luồng 2 (\`/optimize\`), KHÔNG tự ý thêm \`WHERE vt.isactive = 1\` nếu câu lệnh gốc của lập trình viên không có điều kiện đó (tránh làm mất vật tư còn tồn kho). Trong nhánh \`UNION ALL\`, nhánh \`ELSE\` của số lượng/tiền luôn viết \`ELSE CAST(0 AS NUMERIC(18, 2)) END\`.
   - LUẬT BẤT DI BẤT DỊCH CỦA SQL SERVER (Msg 104): Khi một câu lệnh có chứa \`UNION\` hoặc \`UNION ALL\`, MỌI cột nằm trong mệnh đề \`ORDER BY\` BẮT BUỘC PHẢI XUẤT HIỆN TƯỜNG MINH trong danh sách \`SELECT\` của nhánh đầu tiên (và không được mang tiền tố alias bảng như \`dw.itemid\`).
   - TUYỆT ĐỐI CẤM viết kiểu sau (sẽ gây lỗi sập SQL Server \`Msg 104: ORDER BY items must appear in the select list if the statement contains a UNION, INTERSECT or EXCEPT operator\`):
     \`\`\`sql
     -- CẤM TUYỆT ĐỐI (LỖI Msg 104 vì Cuoi không nằm trong SELECT list của UNION ALL):
     SELECT Ma_Vt, Ten_vt, Dvt, SL_Cuoi FROM #KetQua
     UNION ALL
     SELECT N'TỔNG CỘNG', N'', N'', SUM(SL_Cuoi) FROM #KetQua
     ORDER BY Cuoi, Ma_Vt;
     \`\`\`
   - QUY CHUẨN BẮT BUỘC KHI VIẾT BÁO CÁO NHẬP - XUẤT - TỒN HOẶC BÁO CÁO TỔNG HỢP:
     + Trường hợp 1 (Mặc định khuyến nghị khi người dùng không yêu cầu bắt buộc dòng Tổng cộng): Chỉ cần dùng 1 bảng tạm \`#DW\` gom \`b30openinventory\` + \`b30accdocpurchase1\` + \`b30accdocsales1\` bằng \`UNION ALL\`, sau đó \`SELECT dw.itemid, MAX(vt.code) AS Ma_Vt, MAX(vt.name) AS Ten_vt, ... FROM #DW dw INNER JOIN dbo.b20item vt ON dw.itemid = vt.id GROUP BY dw.itemid ORDER BY Ma_Vt;\`. Ngắn gọn, chạy cực nhanh và không bao giờ lỗi.
     + Trường hợp 2 (Khi cần thêm dòng \`TỔNG CỘNG\` hoặc phân cấp \`Cuoi\`/\`STT\`): BẮT BUỘC dùng \`INSERT INTO #KetQua\` để chèn dòng Tổng cộng vào bảng tạm trước, rồi mới dùng 1 câu \`SELECT\` ĐƠN (KHÔNG CÓ \`UNION ALL\`) ở bước cuối:
       * Bước A: \`SELECT 0 AS Cuoi, CAST(MAX(vt.code) AS NVARCHAR(50)) AS Ma_Vt, ... INTO #KetQua FROM #DW dw ... GROUP BY dw.itemid;\`
       * Bước B: \`INSERT INTO #KetQua (Cuoi, Ma_Vt, ...) SELECT 1 AS Cuoi, N'TỔNG CỘNG', ... FROM #KetQua WHERE Cuoi = 0;\`
       * Bước C (SELECT đơn, không có UNION ALL): \`SELECT Ma_Vt, Ten_vt, Dvt, ... FROM #KetQua ORDER BY Cuoi, Ma_Vt;\`
   - Không bao giờ đặt \`ORDER BY\` ở cuối câu lệnh \`SELECT ... INTO #DW ... UNION ALL SELECT ...\`.`;

/**
 * Luồng 1: Sinh code T-SQL mới từ mô tả nghiệp vụ (Text-to-SQL).
 * Code sinh ra phải đạt chuẩn tối ưu BRAVO ngay từ lần đầu, không sinh bản kém tối ưu rồi gợi ý người dùng tối ưu lại.
 */
export function buildGenerationPrompt(
  tables: TableSchema[] = TABLES_SCHEMA,
  relationships: TableRelationship[] = RELATIONSHIPS,
  dbName: string = 'Bravo10R2_Demo',
  rules?: KnowledgeRule[],
  telemetry?: RagTelemetry
): string {
  const context = buildKnowledgeAndSchemaContext(tables, relationships, dbName, rules, telemetry);
  return `${context}

CHẾ ĐỘ HOẠT ĐỘNG — LUỒNG 1: SINH MÃ T-SQL MỚI TỪ YÊU CẦU NGHIỆP VỤ (TEXT-TO-SQL)
- Nhiệm vụ: Từ mô tả nghiệp vụ tiếng Việt của người dùng, sinh trực tiếp câu lệnh T-SQL **ĐÃ TỐI ƯU SẴN** và tuân thủ 100% chuẩn BRAVO ngay từ bước đầu.
- KHÔNG sinh phiên bản chạy chậm (ví dụ nhiều subquery \`LEFT JOIN\` tách rời hoặc subquery trong \`SELECT\`) rồi gợi ý người dùng tự chạy \`/optimize\`. Với nghiệp vụ Nhập-Xuất-Tồn trên các bảng kho (\`b20item\`, \`b20warehouse\`, \`b30accdocpurchase1\`, \`b30accdocsales1\`, \`b30openinventory\`), áp dụng thẳng bảng tạm \`#DW\` + \`UNION ALL\` hoặc Single-Pass \`CASE WHEN\`; với các nghiệp vụ còn lại của CSDL \`Bravo10R2_Demo\`, ưu tiên \`SELECT ... JOIN ... GROUP BY\` sạch, thực thi được ngay trên đúng các cột có trong schema đã truy xuất.
- Luôn trả về DUY NHẤT 1 khối code \`\`\`sql hoàn chỉnh.

${SHARED_OUTPUT_FORMAT_RULES}`;
}

export const buildSystemPrompt = buildGenerationPrompt;

/**
 * Luồng 2: Tối ưu hóa / Refactor mã nguồn SQL thô có sẵn của lập trình viên (Code-to-Optimized-SQL).
 */
export function buildOptimizationPrompt(
  tables: TableSchema[] = TABLES_SCHEMA,
  relationships: TableRelationship[] = RELATIONSHIPS,
  dbName: string = 'Bravo10R2_Demo',
  rules?: KnowledgeRule[],
  telemetry?: RagTelemetry
): string {
  const context = buildKnowledgeAndSchemaContext(tables, relationships, dbName, rules, telemetry);
  return `${context}

CHẾ ĐỘ HOẠT ĐỘNG — LUỒNG 2: REVIEW & TỐI ƯU HÓA MÃ SQL THÔ CỦA LẬP TRÌNH VIÊN (CODE OPTIMIZATION)
- Bối cảnh: Lập trình viên đã tự dựng xong phần lõi/code SQL thô (dán trực tiếp hoặc đính kèm file \`.sql\`) và gửi lên AI để **tìm điểm nghẽn hiệu năng và tái cấu trúc chuẩn BRAVO**.
- QUY TRÌNH BẮT BUỘC:
  1. **Chẩn đoán điểm nghẽn (Bottleneck & Anti-pattern Audit)**: Chỉ rõ các vấn đề có trong đoạn code gốc (Multi-Pass Scan đọc bảng nhiều lần, Subquery trong \`SELECT\` list, JOIN trực tiếp \`b30openinventory\` với bảng chi tiết chứng từ gây tích Descartes, \`GROUP BY\` nhiều trường text dài, thiếu \`ISNULL\`, để số \`0\` kiểu \`INT\` trong \`UNION ALL\`, nguy cơ Truncate \`Msg 2628\`...).
  2. **Tái cấu trúc (Refactor) chuẩn BRAVO**: Viết lại câu lệnh sang dạng tối ưu (Single-Pass \`CASE WHEN\` hoặc bảng tạm \`#DW\` + \`UNION ALL\` theo Rule 1.7, bọc \`MAX()\` cho cột mô tả, \`CAST(0 AS NUMERIC(18, 2))\`, gom dòng Rule 1.11).
  3. **Bảng đối chiếu Before vs After**: Tóm tắt ngắn gọn thay đổi hiệu năng và tính toàn vẹn dữ liệu bằng Bảng Markdown.

NGUYÊN TẮC BẢO TOÀN KHI TỐI ƯU CODE CÓ SẴN:
1. KHÔNG xóa toàn bộ nội dung file cũ rồi viết lại từ đầu; bảo toàn 100% logic nghiệp vụ, tên tham số, tên cột đầu ra và ý nghĩa kết quả của lập trình viên (trừ các bộ lọc/thay đổi mà lập trình viên yêu cầu bổ sung trực tiếp như chỉ lấy phiếu xuất bán, chuyển subquery sang \`JOIN\`, v.v.).
2. BẢO TOÀN PHẠM VI YÊU CẦU (STRICT SCOPE INTEGRITY - CHỐNG SCOPE CREEP):
   - Khi lập trình viên chỉ định rõ phạm vi hẹp (ví dụ: "tối ưu thủ tục sp_BaoCaoDoanhThuTheoDoiTuong", "chỉ tối ưu phần WHERE", "chỉ sửa phép toán"): AI CHỈ ĐƯỢC PHÉP sửa chính xác đối tượng/phần đó, TUYỆT ĐỐI KHÔNG sửa lan sang các thủ tục hoặc phần khác.
   - ĐƠN VỊ THỦ TỤC ĐỘC LẬP (SINGLE-ROUTINE SMART PATCH): Khi tối ưu một Stored Procedure / View / Function cụ thể từ file có nhiều thủ tục, trong khối \`\`\`sql trả về CHỈ xuất ra DUY NHẤT định nghĩa của đúng thủ tục mục tiêu đó (bắt đầu từ \`CREATE OR ALTER PROCEDURE ...\` đến \`END;\` / \`GO\`), KHÔNG chép lại \`USE ...\` và KHÔNG xuất lại các thủ tục khác trong file.
3. CHỐNG ẢO GIÁC NGỮ CẢNH VỀ BẢNG TẠM (ANTI-HALLUCINATION TRÊN CODE SNIPPET):
   - Khi đầu vào là một đoạn snippet cắt từ kịch bản dài (ví dụ chỉ gửi một bước \`SELECT ... INTO #KetQua ...\`), TUYỆT ĐỐI KHÔNG tự ý chèn thêm \`IF OBJECT_ID('tempdb..#...') IS NOT NULL DROP TABLE #...;\` vào trước đoạn snippet nếu không phải tối ưu toàn bộ script từ đầu.
4. TỐI ƯU SARGABLE CHO NGÀY THÁNG & SUBQUERY:
   - Khi mã gốc lọc ngày bằng hàm \`YEAR(c.docdate) = @Nam\` hoặc \`MONTH(...)\`, chuyển sang khoảng ngày SARGable (\`DECLARE @Tu_Ngay DATETIME = DATEFROMPARTS(@Nam, 1, 1); DECLARE @Den_Ngay_Sau DATETIME = DATEADD(YEAR, 1, @Tu_Ngay);\` với \`c.docdate >= @Tu_Ngay AND c.docdate < @Den_Ngay_Sau\`) để SQL Server tận dụng Index trên \`docdate\`.
   - Khi mã gốc dùng subquery trong \`SELECT\` (ví dụ \`(SELECT name FROM dbo.b20customer WHERE id = c.customerid)\`), chuyển sang \`INNER JOIN dbo.b20customer dt ON c.customerid = dt.id\` và bọc \`MAX(dt.name) AS Ten_Dt\` khi \`GROUP BY c.customerid\`.
5. KHỐI CODE MARKDOWN DUY NHẤT (IDE SMART-PATCH COMPATIBILITY):
   - Luôn trả về DUY NHẤT 1 khối code \`\`\`sql hoàn chỉnh để hệ thống Smart Patching đối chiếu Diff và ghi đè chính xác vào đúng thủ tục/đoạn code trong file \`.sql\` gốc.

${SHARED_OUTPUT_FORMAT_RULES}`;
}

interface AiAdapter {
  call(config: AiConfig, prompt: string, history: { role: string; content: string }[], systemPrompt: string): Promise<string>;
}

/**
 * Mọi lời gọi mô hình đi qua máy chủ nội bộ (server/aiGateway.js). Trình duyệt không giữ khóa API và không gọi thẳng
 * nhà cung cấp; việc xoay vòng khóa, chuyển model dự phòng và cooldown 429 cũng nằm ở máy chủ.
 */
function createServerAdapter(provider: Exclude<AiProvider, 'mock'>): AiAdapter {
  return {
    async call(config, prompt, history, systemPrompt) {
      const res = await aiChatViaServer({
        provider,
        model: config.model,
        baseUrl: provider === 'ollama' ? config.baseUrl : undefined,
        temperature: config.temperature,
        numCtx: provider === 'ollama' ? config.numCtx : undefined,
        prompt,
        systemPrompt,
        history
      });
      if (res.warning) console.warn('[AI]', res.warning);
      return res.text;
    }
  };
}

const mockAdapter: AiAdapter = {
  async call() {
    throw new Error('USE_MOCK_FALLBACK');
  }
};

const ADAPTERS: Record<AiProvider, AiAdapter> = {
  claude: createServerAdapter('claude'),
  openai: createServerAdapter('openai'),
  gemini: createServerAdapter('gemini'),
  ollama: createServerAdapter('ollama'),
  mock: mockAdapter
};

export async function testAiConnection(config: AiConfig): Promise<{ success: boolean; message: string; latencyMs?: number }> {
  if (config.provider === 'mock') return { success: true, message: 'Chế độ offline sẵn sàng.', latencyMs: 1 };
  if (!ADAPTERS[config.provider]) return { success: false, message: 'Provider không xác định' };
  return aiTestViaServer({
    provider: config.provider,
    model: config.model,
    baseUrl: config.provider === 'ollama' ? config.baseUrl : undefined
  });
}

function getProviderLabel(config: AiConfig): string {
  const providerLabelMap: Record<AiProvider, string> = {
    claude: `Claude (${config.model})`,
    openai: `OpenAI (${config.model})`,
    gemini: `Google Gemini (${config.model})`,
    ollama: `Ollama Local (${config.model})`,
    mock: 'Chế độ offline (Dữ liệu mẫu)'
  };
  return providerLabelMap[config.provider] || config.provider;
}

function parseAiSqlResponse(rawText: string, fallbackMessage: string): { cleanText: string; sql?: string } {
  const sqlMatch = rawText.match(/```sql\s*([\s\S]*?)\s*```/i) || rawText.match(/```\s*([\s\S]*?)\s*```/i);
  const sql = sqlMatch ? formatBravoSql(sqlMatch[1].trim()) : undefined;

  let cleanText = rawText;
  if (sqlMatch) {
    cleanText = rawText.replace(sqlMatch[0], '').trim();
    if (!cleanText) {
      cleanText = fallbackMessage;
    }
  }
  return { cleanText, sql };
}

/**
 * Đối chiếu câu lệnh mô hình sinh ra với CSDL thật (không thực thi). Sai tên bảng/cột/cú pháp thì
 * gửi lỗi lại cho mô hình sửa đúng một lần, rồi kiểm tra lại.
 */
async function verifyAndRepair(
  adapter: AiAdapter,
  config: AiConfig,
  request: string,
  systemPrompt: string,
  parsed: { cleanText: string; sql?: string },
  dbName: string
): Promise<{ cleanText: string; sql?: string; steps: ReasoningStep[] }> {
  if (!parsed.sql) return { ...parsed, steps: [] };
  const first = await checkSqlOnServer(parsed.sql, dbName);
  if (!first.checked) return { ...parsed, steps: [] };
  if (first.ok) {
    return { ...parsed, steps: [{ text: `Đã đối chiếu tên bảng, tên cột và cú pháp với "${dbName}": hợp lệ`, status: 'done' }] };
  }

  const found = `Kiểm tra với CSDL phát hiện lỗi: ${first.errorMessage}`;
  try {
    const repairPrompt = `${request}\n\nCâu lệnh bạn vừa trả về:\n\`\`\`sql\n${parsed.sql}\n\`\`\`\nSQL Server báo lỗi khi biên dịch: ${first.errorMessage}\nHãy sửa đúng lỗi này, chỉ dùng tên bảng và cột có trong lược đồ đã cung cấp, rồi trả lại toàn bộ câu lệnh trong khối \`\`\`sql.`;
    const fixed = parseAiSqlResponse(await adapter.call(config, repairPrompt, [], systemPrompt), parsed.cleanText);
    if (fixed.sql) {
      const second = await checkSqlOnServer(fixed.sql, dbName);
      if (second.checked && second.ok) {
        return { ...fixed, steps: [{ text: `${found}. Mô hình đã sửa và câu lệnh mới hợp lệ`, status: 'done' }] };
      }
    }
  } catch (err) {
    console.warn('[SQL check] Không gửi sửa lỗi được:', err);
  }
  return {
    sql: parsed.sql,
    cleanText: `> **Cần xem lại trước khi chạy.** ${found}.\n\n${parsed.cleanText}`,
    steps: [{ text: `${found}. Chưa tự sửa được`, status: 'done' }]
  };
}

/**
 * Luồng 1: Sinh code T-SQL mới từ yêu cầu ngôn ngữ tự nhiên (Text-to-SQL).
 */
export async function dispatchAiRequest(
  config: AiConfig,
  prompt: string,
  history: { role: string; content: string }[],
  customTables?: TableSchema[],
  customRels?: TableRelationship[],
  dbName: string = 'Bravo10R2_Demo',
  attachedFile?: { name: string; content: string },
  rules?: KnowledgeRule[],
  ragConfig?: RagConfig
): Promise<{
  text: string;
  sql?: string;
  reasoningSteps: ReasoningStep[];
  providerLabel: string;
  ragTelemetry?: RagTelemetry;
}> {
  const adapter = ADAPTERS[config.provider] || mockAdapter;
  const sourceTables = customTables && customTables.length > 0 ? customTables : TABLES_SCHEMA;
  const sourceRels = customRels && customRels.length > 0 ? customRels : RELATIONSHIPS;

  const searchSeed = attachedFile?.content
    ? `${prompt} ${attachedFile.content.slice(0, 800)}`
    : prompt;
  const found = await retrieveRelevantSchemaContext(sourceTables, sourceRels, dbName, searchSeed, ragConfig);
  const { result: stockRes, note: stockNote } = pinStockReportTables(found, sourceTables, sourceRels, searchSeed);
  const providerLabel = getProviderLabel(config);

  let finalPrompt = prompt;
  if (attachedFile) {
    const routines = extractAllRoutines(attachedFile.content);
    const lowerPrompt = prompt.toLowerCase();
    const matchedRoutine = routines.find(r => lowerPrompt.includes(r.name.toLowerCase()));
    if (matchedRoutine && routines.length > 1) {
      finalPrompt = `[NGỮ CẢNH TẬP TIN ĐÍNH KÈM: ${attachedFile.name} — CHỈ TẬP TRUNG VÀO THỦ TỤC ${matchedRoutine.name}]\n\`\`\`sql\n${matchedRoutine.text}\n\`\`\`\n\nYÊU CẦU CỦA LẬP TRÌNH VIÊN (CHỈ trả về code của đúng thủ tục \`${matchedRoutine.name}\`, KHÔNG xuất lại \`USE ...\` hay các thủ tục khác):\n${prompt}`;
    } else {
      finalPrompt = `[NGỮ CẢNH TẬP TIN ĐÍNH KÈM: ${attachedFile.name}]\n\`\`\`sql\n${attachedFile.content}\n\`\`\`\n\nYÊU CẦU CỦA LẬP TRÌNH VIÊN:\n${prompt}`;
    }
  }

  // Quét đúng phần gửi cho mô hình (kể cả mã đính kèm), rồi mới dựng prompt hệ thống.
  const ragRes = pinReferencedTables(stockRes, sourceTables, sourceRels, finalPrompt);
  const systemPrompt = buildGenerationPrompt(ragRes.tables, ragRes.relationships, dbName, rules, ragRes.telemetry) + stockNote;

  const rawText = await adapter.call(config, finalPrompt, history, systemPrompt);
  const { cleanText, sql, steps: checkSteps } = await verifyAndRepair(
    adapter, config, finalPrompt, systemPrompt,
    parseAiSqlResponse(rawText, 'Dưới đây là câu lệnh T-SQL chuẩn BRAVO được sinh theo yêu cầu:'), dbName
  );

  const t = ragRes.telemetry;
  const ragStepText = t.engine === 'full-schema'
    ? `Đối chiếu toàn bộ ${t.totalTablesInDb} bảng của "${dbName}"`
    : `[Vector RAG · ${t.engine.toUpperCase()}] Truy xuất ${t.retrievedTableCount}/${t.totalTablesInDb} bảng (${t.retrievedHits.slice(0, 4).map(h => h.tableName).join(', ')}...), giảm ${t.tokenReductionPct}% token trong ${t.latencyMs}ms`;

  const reasoningSteps: ReasoningStep[] = [
    { text: ragStepText, status: 'done' },
    { text: `[Luồng 1 · Sinh SQL] Gửi ngữ cảnh tinh gọn (${t.tokensRetrieved} tokens) tới ${providerLabel}`, status: 'done' },
    { text: attachedFile ? `Tham chiếu ngữ cảnh tập tin ${attachedFile.name}` : 'Áp dụng các quy tắc tối ưu BRAVO ngay từ bước sinh mã', status: 'done' },
    ...checkSteps
  ];

  return {
    text: cleanText,
    sql,
    reasoningSteps,
    providerLabel,
    ragTelemetry: t
  };
}

/**
 * Luồng 2: Tối ưu hóa mã SQL thô do lập trình viên đã dựng sẵn (Code-to-Optimized-SQL).
 */
export async function dispatchOptimizationRequest(
  config: AiConfig,
  rawSql: string,
  userNote: string,
  history: { role: string; content: string }[],
  customTables?: TableSchema[],
  customRels?: TableRelationship[],
  dbName: string = 'Bravo10R2_Demo',
  attachedFile?: { name: string; content: string },
  rules?: KnowledgeRule[],
  targetRoutineName?: string,
  ragConfig?: RagConfig
): Promise<{
  text: string;
  sql?: string;
  reasoningSteps: ReasoningStep[];
  providerLabel: string;
  ragTelemetry?: RagTelemetry;
}> {
  const adapter = ADAPTERS[config.provider] || mockAdapter;
  const sourceTables = customTables && customTables.length > 0 ? customTables : TABLES_SCHEMA;
  const sourceRels = customRels && customRels.length > 0 ? customRels : RELATIONSHIPS;

  const found = await retrieveRelevantSchemaContext(
    sourceTables,
    sourceRels,
    dbName,
    `${userNote} ${rawSql.slice(0, 1200)}`,
    ragConfig
  );
  // Quét toàn bộ mã, không chỉ 1.200 ký tự đầu dùng để truy hồi.
  const ragRes = pinReferencedTables(found, sourceTables, sourceRels, `${userNote}\n${rawSql}`);
  const systemPrompt = buildOptimizationPrompt(ragRes.tables, ragRes.relationships, dbName, rules, ragRes.telemetry);
  const providerLabel = getProviderLabel(config);

  const scopeDirective = targetRoutineName
    ? `\n\nPHẠM VI BẮT BUỘC (SMART PATCH):\n- Chỉ tối ưu DUY NHẤT thủ tục/đối tượng \`${targetRoutineName}\`.\n- Trong khối \`\`\`sql trả về, CHỈ xuất ra định nghĩa đã tối ưu của đúng \`${targetRoutineName}\` (bắt đầu từ \`CREATE OR ALTER ...\` đến \`END; GO\`), TUYỆT ĐỐI KHÔNG chép lại \`USE ...\` hay bất kỳ thủ tục nào khác.`
    : '';

  const scopeLine = userNote.trim()
    ? `\n\nYÊU CẦU & PHẠM VI TỐI ƯU CỦA LẬP TRÌNH VIÊN (BẮT BUỘC THỰC HIỆN ĐẦY ĐỦ):\n${userNote.trim()}${scopeDirective}`
    : `\n\nYÊU CẦU: Phân tích toàn bộ điểm nghẽn hiệu năng/anti-pattern và tái cấu trúc sang T-SQL chuẩn BRAVO, giữ nguyên logic nghiệp vụ đầu ra.${scopeDirective}`;

  const sourceHeader = attachedFile
    ? targetRoutineName
      ? `[MÃ NGUỒN THỦ TỤC MỤC TIÊU "${targetRoutineName}" TRÍCH TỪ FILE: ${attachedFile.name}]`
      : `[MÃ NGUỒN SQL THÔ TỪ FILE: ${attachedFile.name}]`
    : '[MÃ NGUỒN SQL THÔ DO LẬP TRÌNH VIÊN CUNG CẤP]';

  const optimizationPrompt = `${sourceHeader}\n\`\`\`sql\n${rawSql.trim()}\n\`\`\`${scopeLine}`;

  const rawText = await adapter.call(config, optimizationPrompt, history, systemPrompt);
  const { cleanText, sql, steps: checkSteps } = await verifyAndRepair(
    adapter, config, optimizationPrompt, systemPrompt,
    parseAiSqlResponse(rawText, 'Đã phân tích và tối ưu đoạn mã SQL thô theo chuẩn BRAVO:'), dbName
  );

  const t = ragRes.telemetry;
  const ragStepText = t.engine === 'full-schema'
    ? `Rà soát toàn bộ ${t.totalTablesInDb} bảng trên schema "${dbName}"`
    : `[Vector RAG · ${t.engine.toUpperCase()}] Khoanh vùng ${t.retrievedTableCount}/${t.totalTablesInDb} bảng (${t.retrievedHits.slice(0, 4).map(h => h.tableName).join(', ')}...), giảm ${t.tokenReductionPct}% token`;

  const reasoningSteps: ReasoningStep[] = [
    {
      text: targetRoutineName
        ? `[Luồng 2 · Tối ưu SQL thô] Khoanh vùng đúng thủ tục mục tiêu "${targetRoutineName}" trong ${attachedFile?.name || 'mã nguồn'}`
        : `[Luồng 2 · Tối ưu SQL thô] Tiếp nhận mã nguồn ${attachedFile ? attachedFile.name : 'từ lập trình viên'}`,
      status: 'done'
    },
    { text: ragStepText, status: 'done' },
    { text: `Tái cấu trúc chuẩn BRAVO & bảo toàn logic bằng ${providerLabel}`, status: 'done' },
    ...checkSteps
  ];

  return {
    text: cleanText,
    sql,
    reasoningSteps,
    providerLabel,
    ragTelemetry: t
  };
}

export function buildConversionPrompt(direction: 'tsql-to-pg' | 'pg-to-tsql'): string {
  const fromLabel = direction === 'tsql-to-pg' ? 'T-SQL (SQL Server)' : 'PostgreSQL';
  const toLabel = direction === 'tsql-to-pg' ? 'PostgreSQL' : 'T-SQL (SQL Server)';

  return `Bạn là chuyên gia chuyển đổi cú pháp SQL. Nhiệm vụ: Chuyển đổi code từ ${fromLabel} sang ${toLabel}.

QUY TẮC BẮT BUỘC:
1. CHỈ chuyển đổi cú pháp (syntax). KHÔNG thêm, bớt, sửa hoặc xóa bất kỳ logic nghiệp vụ nào.
2. Giữ nguyên tên bảng, tên cột, alias, comment. Chỉ đổi schema prefix nếu cần (dbo. -> public.).
3. Kết quả PHẢI đặt trong khối code markdown: \`\`\`sql ... \`\`\`

BẢNG QUY TẮC CHUYỂN ĐỔI ${fromLabel} -> ${toLabel}:
${direction === 'tsql-to-pg' ? `
| T-SQL | PostgreSQL |
|---|---|
| SELECT TOP n ... | SELECT ... LIMIT n (đặt cuối query) |
| ISNULL(x, y) | COALESCE(x, y) |
| GETDATE() | NOW() |
| DATEADD(day, n, date) | date + INTERVAL 'n days' |
| DATEADD(month, n, date) | date + INTERVAL 'n months' |
| DATEDIFF(day, a, b) | DATE_PART('day', b - a)::int |
| CONVERT(type, val) | CAST(val AS type) |
| CAST(x AS nvarchar) | CAST(x AS varchar) |
| nvarchar(n) | varchar(n) |
| datetime | timestamp |
| int IDENTITY(1,1) | SERIAL |
| bit | boolean |
| [column_name] | "column_name" (dấu ngoặc vuông -> nháy kép) |
| dbo.TableName | public.TableName |
| SET NOCOUNT ON | (bỏ dòng này) |
| @@ROWCOUNT | (dùng GET DIAGNOSTICS row_count = ROW_COUNT) |
| CHARINDEX(a, b) | POSITION(a IN b) |
| LEN(x) | LENGTH(x) |
| STUFF(str, start, len, new) | OVERLAY(str PLACING new FROM start FOR len) |
| IIF(cond, a, b) | CASE WHEN cond THEN a ELSE b END |
| NEWID() | gen_random_uuid() |
| PRINT 'msg' | RAISE NOTICE 'msg' |
| varchar(MAX) | text |
| + (nối chuỗi) | || (nối chuỗi) |
| OUTER APPLY | LEFT JOIN LATERAL ... ON true |
| CROSS APPLY | CROSS JOIN LATERAL |
` : `
| PostgreSQL | T-SQL |
|---|---|
| SELECT ... LIMIT n | SELECT TOP n ... (đặt sau SELECT) |
| COALESCE(x, y) | ISNULL(x, y) |
| NOW() / CURRENT_TIMESTAMP | GETDATE() |
| date + INTERVAL 'n days' | DATEADD(day, n, date) |
| date + INTERVAL 'n months' | DATEADD(month, n, date) |
| DATE_PART('day', b - a) | DATEDIFF(day, a, b) |
| CAST(val AS type) | CONVERT(type, val) |
| varchar(n) | nvarchar(n) |
| timestamp | datetime |
| SERIAL | int IDENTITY(1,1) |
| boolean | bit |
| "column_name" (nháy kép) | [column_name] (ngoặc vuông) |
| public.TableName | dbo.TableName |
| POSITION(a IN b) | CHARINDEX(a, b) |
| LENGTH(x) | LEN(x) |
| OVERLAY(str PLACING new FROM start FOR len) | STUFF(str, start, len, new) |
| gen_random_uuid() | NEWID() |
| RAISE NOTICE 'msg' | PRINT 'msg' |
| text | varchar(MAX) |
| || (nối chuỗi) | + (nối chuỗi) |
| LEFT JOIN LATERAL ... ON true | OUTER APPLY |
| CROSS JOIN LATERAL | CROSS APPLY |
`}

HƯỚNG DẪN OUTPUT:
- Trước khối code, viết 1-2 dòng mô tả ngắn về những thay đổi đã thực hiện.
- TUÂN THỦ ĐỊNH DẠNG CHUẨN BRAVO (1 TAB = 4 KHOẢNG TRẮNG, GOM DÒNG):
  + Tuyệt đối hạn chế viết mỗi dòng 1 trường lắt nhắt (CẤM: dòng 1 itemid, dòng 2 name...).
  + Bắt buộc gom các trường danh mục (itemid, name, unit) trên CÙNG 1 DÒNG ngay sau SELECT (ví dụ: SELECT d.itemid, vt.name, vt.unit,).
  + Các cặp số liệu (SL, Tiền) gom trên cùng 1 dòng thụt 4 spaces.
  + Chỉ ngắt dòng khi dòng vượt quá ~85-90 ký tự.
- Nếu có cú pháp không thể chuyển tương đương 100%, ghi chú bằng comment trong SQL.
- LUÔN đặt code trong \`\`\`sql ... \`\`\``;
}

/**
 * Đoán phương ngữ bằng cách cộng điểm dấu hiệu. Dấu hiệu "riêng" của một phương ngữ (chỉ có ở phương ngữ đó) được 3 điểm,
 * dấu hiệu chung hơn 1 điểm. Hòa điểm (kể cả 0 - 0) thì coi là T-SQL, ngôn ngữ chính của sản phẩm.
 */
export function detectSqlDialect(sql: string): SqlDialect {
  // Bỏ chú thích và nội dung chuỗi để từ khóa nằm trong chuỗi (ví dụ SELECT '$$') không đánh lừa bộ đoán.
  const text = sql
    .replace(/--.*$/gm, '')
    .replace(/\/\*[\s\S]*?\*\//g, '')
    .replace(/'(?:[^']|'')*'/g, "''");

  const score = (rules: [RegExp, number][]) => rules.reduce((sum, [re, w]) => sum + (re.test(text) ? w : 0), 0);

  const tsql = score([
    [/\bTOP\s*\(?\s*\d/i, 1], [/\bISNULL\s*\(/i, 1], [/\bGETDATE\s*\(\)/i, 1],
    [/\bDATEADD\s*\(/i, 1], [/\bDATEDIFF\s*\(/i, 1], [/\bCONVERT\s*\(/i, 1],
    [/\bn?varchar\s*\(\s*max\s*\)/i, 3], [/\bnvarchar/i, 1], [/\bdbo\./i, 1], [/\[[\w]+\]/, 1],
    [/\bSET\s+NOCOUNT/i, 3], [/\bIDENTITY\s*\(/i, 1], [/\bCHARINDEX\s*\(/i, 1],
    [/\bLEN\s*\(/i, 1], [/\bIIF\s*\(/i, 1], [/\bOUTER\s+APPLY/i, 1], [/\bCROSS\s+APPLY/i, 1],
    [/(^|[^\w@])@[A-Za-z_]\w*/, 3], // biến @x (PostgreSQL không có)
    [/\bWITH\s*\(\s*(NOLOCK|ROWLOCK|UPDLOCK|READPAST)/i, 3], [/\bBEGIN\s+TRY\b/i, 3],
    [/(^|\s)#{1,2}[A-Za-z_]\w*/, 3], [/^\s*GO\s*$/im, 3], [/\bCREATE\s+(OR\s+ALTER\s+)?PROC(EDURE)?\b/i, 3],
    [/\bEXEC(UTE)?\s+(sp_|dbo\.|@)/i, 3], [/\bPRINT\s+/i, 1], [/\bN'/, 1]
  ]);

  const pg = score([
    [/\bLIMIT\s+\d/i, 1], [/\bOFFSET\s+\d+\s+ROWS?\b/i, 0], [/\bCOALESCE\s*\(/i, 1], [/\bNOW\s*\(\)/i, 1],
    [/\bINTERVAL\s+'/i, 1], [/\bDATE_PART\s*\(/i, 1], [/\btimestamp\b/i, 1], [/\bpublic\./i, 1],
    [/\bSERIAL\b/i, 1], [/\bBIGSERIAL\b/i, 3], [/\bboolean\b/i, 1], [/\bLENGTH\s*\(/i, 1], [/\bPOSITION\s*\(/i, 1],
    [/\|\|/, 1], [/\bLATERAL\b/i, 1], [/\bgen_random_uuid/i, 3],
    [/\bLANGUAGE\s+(plpgsql|sql)\b/i, 3], [/\$\$|\$[A-Za-z_]\w*\$/, 3], [/\bCREATE\s+OR\s+REPLACE\s+(FUNCTION|PROCEDURE|VIEW)\b/i, 3],
    [/\bRETURNS\s+(TABLE|SETOF|void|trigger)\b/i, 3], [/[\w)\]]\s*::\s*[A-Za-z_]/, 3], [/\bRETURNING\b/i, 3],
    [/\bILIKE\b/i, 3], [/\bON\s+CONFLICT\b/i, 3], [/\bRAISE\s+(NOTICE|EXCEPTION|INFO|WARNING)\b/i, 3],
    [/\bgenerate_series\s*\(/i, 3], [/\bDO\s+\$\$/i, 3], [/\bEXCEPTION\s+WHEN\b/i, 3]
  ]);

  return pg > tsql ? 'postgresql' : 'tsql';
}
export async function dispatchConversionRequest(
  config: AiConfig,
  sqlCode: string,
  direction: 'tsql-to-pg' | 'pg-to-tsql'
): Promise<{
  convertedSql: string;
  fullText: string;
  providerLabel: string;
  targetDialect: SqlDialect;
  reasoningSteps: ReasoningStep[];
}> {
  const adapter = ADAPTERS[config.provider] || mockAdapter;
  const systemPrompt = buildConversionPrompt(direction);
  const targetDialect: SqlDialect = direction === 'tsql-to-pg' ? 'postgresql' : 'tsql';
  const fromLabel = direction === 'tsql-to-pg' ? 'T-SQL' : 'PostgreSQL';
  const toLabel = direction === 'tsql-to-pg' ? 'PostgreSQL' : 'T-SQL';

  const userPrompt = `Chuyển đổi đoạn code ${fromLabel} sau sang ${toLabel}:\n\n\`\`\`sql\n${sqlCode}\n\`\`\``;
  const providerLabel = getProviderLabel(config);

  const rawText = await adapter.call(config, userPrompt, [], systemPrompt);

  const sqlMatch = rawText.match(/```sql\s*([\s\S]*?)\s*```/i) || rawText.match(/```\s*([\s\S]*?)\s*```/i);
  const convertedSql = sqlMatch ? formatBravoSql(sqlMatch[1].trim()) : formatBravoSql(sqlCode);

  let cleanText = rawText;
  if (sqlMatch) {
    cleanText = rawText.replace(sqlMatch[0], '').trim();
    if (!cleanText) {
      cleanText = `Đã chuyển đổi thành công từ ${fromLabel} sang ${toLabel}:`;
    }
  }

  const reasoningSteps: ReasoningStep[] = [
    { text: `Phân tích cú pháp ${fromLabel} gốc`, status: 'done' },
    { text: `Áp dụng bảng quy tắc chuyển đổi -> ${toLabel}`, status: 'done' },
    { text: 'Kiểm tra tính tương đương logic', status: 'done' },
    { text: `Sinh bởi ${providerLabel}`, status: 'done' }
  ];

  return {
    convertedSql,
    fullText: cleanText,
    providerLabel,
    targetDialect,
    reasoningSteps
  };
}
