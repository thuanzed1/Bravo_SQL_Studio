export type FileWriteMode = 'smart-patch' | 'append' | 'replace-all';

export interface PatchAnalysisResult {
  mode: FileWriteMode;
  foundMatch: boolean;
  /** 'ambiguous': không chắc ranh giới đối tượng/câu lệnh cần thay, nên không thay mà nối cuối file để không mất mã. */
  matchType: 'routine' | 'query' | 'exact' | 'append' | 'replace-all' | 'marker' | 'line-range' | 'ambiguous' | 'none';
  startLine: number;
  endLine: number;
  totalOriginalLines: number;
  changedLinesCount: number;
  routineName?: string;
  originalBlockPreview?: string;
  newBlockPreview: string;
  originalBlockFull?: string;
  newBlockFull: string;
  description: string;
  updatedContent: string;
}

export interface ParsedRoutine {
  type: string;
  schema?: string;
  name: string;
  headerStart: number;
  endIndex: number;
  startLine: number;
  endLine: number;
  text: string;
  /**
   * false khi không có GO kết thúc đối tượng và phía sau còn câu lệnh khác mà không đánh dấu được
   * đó là phần thân hay câu lệnh riêng (ví dụ GRANT ngay sau thủ tục không BEGIN...END).
   */
  boundaryConfident: boolean;
}

/**
 * Ngưỡng Jaccard mặc định khi so khớp câu lệnh rời (có thể đổi qua options.threshold).
 * 0,65 là ngưỡng nhỏ nhất (bước 0,05) cho kết quả không làm mất lệnh nào trên cả 9 bộ ca tự sinh (864 ca);
 * ngưỡng 0,45 cũ làm mất lệnh ở 1 - 8% số ca. Số liệu: danh_gia_thuc_nghiem/ket_qua/smart_patch_tong_hop.md.
 */
export const DEFAULT_MATCH_THRESHOLD = 0.65;

export interface PatchOptions {
  /** Ngưỡng độ tương đồng Jaccard để chấp nhận một khối là đích thay thế. */
  threshold?: number;
  /** Thay đúng các dòng này (đánh số từ 1, gồm cả hai đầu); chắc chắn hơn mọi cách đoán. */
  lineRange?: { start: number; end: number };
}

/* ---------------------------------------------------------------------------
 * Tách câu lệnh T-SQL (không dùng cây cú pháp: đây là bộ quét từ khóa nhận biết chuỗi, chú thích,
 * ngoặc và khối BEGIN/END/CASE). Dùng để biết một vùng văn bản chứa đúng một câu lệnh hay nhiều.
 * ------------------------------------------------------------------------- */

/** Thay chú thích và nội dung chuỗi bằng khoảng trắng nhưng giữ nguyên độ dài và xuống dòng. */
export function maskNoise(sql: string): string {
  const out = sql.split('');
  const n = sql.length;
  let i = 0;
  const blank = (from: number, to: number) => {
    for (let k = from; k < to; k++) if (out[k] !== '\n' && out[k] !== '\r') out[k] = ' ';
  };
  while (i < n) {
    const ch = sql[i];
    if (ch === '-' && sql[i + 1] === '-') {
      const s = i;
      while (i < n && sql[i] !== '\n') i++;
      blank(s, i);
    } else if (ch === '/' && sql[i + 1] === '*') {
      const s = i;
      let depth = 1;
      i += 2;
      while (i < n && depth > 0) {
        if (sql[i] === '/' && sql[i + 1] === '*') { depth++; i += 2; }
        else if (sql[i] === '*' && sql[i + 1] === '/') { depth--; i += 2; }
        else i++;
      }
      blank(s, i);
    } else if (ch === "'") {
      const s = i;
      i++;
      while (i < n) {
        if (sql[i] === "'" && sql[i + 1] === "'") { i += 2; continue; }
        if (sql[i] === "'") { i++; break; }
        i++;
      }
      blank(s + 1, i - 1 > s ? i - 1 : i);
    } else {
      i++;
    }
  }
  return out.join('');
}

const STATEMENT_START = new Set([
  'SELECT', 'INSERT', 'UPDATE', 'DELETE', 'MERGE', 'WITH', 'DECLARE', 'SET', 'EXEC', 'EXECUTE', 'IF', 'WHILE',
  'RETURN', 'PRINT', 'GRANT', 'REVOKE', 'DENY', 'DROP', 'TRUNCATE', 'CREATE', 'ALTER', 'USE', 'BEGIN', 'COMMIT',
  'ROLLBACK', 'OPEN', 'CLOSE', 'FETCH', 'DEALLOCATE', 'RAISERROR', 'THROW', 'BACKUP', 'RESTORE', 'WAITFOR'
]);
const DML_START = new Set(['SELECT', 'INSERT', 'UPDATE', 'DELETE', 'MERGE', 'EXEC', 'EXECUTE', 'SET', 'PRINT', 'RETURN', 'WITH', 'BEGIN', 'IF', 'WHILE']);

export interface SqlStatement {
  index: number;
  length: number;
  text: string;
  kind: string;
}

/**
 * Tách thành các câu lệnh cấp cao nhất. Dấu ranh giới: `;`, dòng `GO`, hoặc dòng bắt đầu bằng từ khóa mở
 * câu lệnh (SELECT, UPDATE, GRANT...) khi không ở trong ngoặc/khối và không phải phần nối tiếp
 * (UNION ALL ... SELECT, INSERT ... SELECT, IF ... UPDATE, CREATE VIEW ... AS SELECT).
 * `greedyRoutines`: CREATE PROC/FUNCTION/TRIGGER nuốt mọi thứ tới GO (đúng ngữ nghĩa T-SQL).
 */
export function splitStatements(sql: string, greedyRoutines = true): SqlStatement[] {
  const masked = maskNoise(sql);
  const stmts: SqlStatement[] = [];
  const tokenRe = /[A-Za-z_@#][\w@#$]*|[();]/g;

  let curStart = -1;
  let curKind = '';
  let parenDepth = 0;
  let blockDepth = 0;
  let prevTok = '';
  let bodyUsed = false; // IF/WHILE/ELSE được nối tiếp đúng một câu lệnh thân
  let greedy = false;
  let lineStartIdx = 0;

  const close = (end: number) => {
    if (curStart >= 0) {
      const text = sql.substring(curStart, end).trim();
      if (text) {
        const lead = sql.substring(curStart, end).search(/\S/);
        stmts.push({ index: curStart + lead, length: text.length, text, kind: curKind });
      }
    }
    curStart = -1; curKind = ''; parenDepth = 0; blockDepth = 0; prevTok = ''; bodyUsed = false; greedy = false;
  };

  let m: RegExpExecArray | null;
  while ((m = tokenRe.exec(masked)) !== null) {
    const tok = m[0];
    const up = tok.toUpperCase();
    const pos = m.index;
    const nl = masked.lastIndexOf('\n', pos - 1);
    lineStartIdx = nl + 1;
    const atLineStart = masked.substring(lineStartIdx, pos).trim() === '';

    if (up === 'GO' && atLineStart && /^[ \t]*(?:\d+)?[ \t]*(?:\r?\n|$)/.test(masked.substring(pos + 2))) {
      close(pos);
      tokenRe.lastIndex = pos + 2;
      continue;
    }
    if (tok === '(') { parenDepth++; if (curStart < 0) { curStart = pos; curKind = '('; } prevTok = tok; continue; }
    if (tok === ')') { parenDepth = Math.max(0, parenDepth - 1); prevTok = tok; continue; }
    if (tok === ';') {
      if (parenDepth === 0 && blockDepth === 0 && !greedy) {
        close(pos + 1);
        continue;
      }
      prevTok = tok;
      continue;
    }

    if (parenDepth === 0 && blockDepth === 0 && STATEMENT_START.has(up) && atLineStart) {
      let continuation = false;
      if (curStart >= 0) {
        if (greedy) continuation = true;
        else if (['UNION', 'ALL', 'INTERSECT', 'EXCEPT', 'AS', 'THEN'].includes(prevTok)) continuation = true;
        else if (curKind === 'INSERT' && up === 'SELECT') continuation = true;
        else if ((curKind === 'CREATE' || curKind === 'ALTER') && up === 'SELECT') continuation = true;
        else if (curKind === 'WITH' && !bodyUsed && ['SELECT', 'INSERT', 'UPDATE', 'DELETE', 'MERGE'].includes(up)) { continuation = true; bodyUsed = true; }
        else if (['IF', 'WHILE', 'ELSE'].includes(curKind) && !bodyUsed && DML_START.has(up)) { continuation = true; bodyUsed = true; }
      }
      if (!continuation) {
        close(pos);
      }
    }
    if (up === 'ELSE' && atLineStart && parenDepth === 0 && blockDepth === 0 && curStart >= 0 && ['IF', 'ELSE', 'WHILE'].includes(curKind)) {
      bodyUsed = false; // ELSE mở thêm một thân nữa cho câu IF đang mở
      prevTok = up;
      continue;
    }
    if (curStart < 0) {
      curStart = pos;
      curKind = up;
      if (greedyRoutines && (up === 'CREATE' || up === 'ALTER')) {
        const rest = masked.substring(pos + tok.length, pos + tok.length + 80).toUpperCase();
        if (/^\s+(?:OR\s+ALTER\s+)?(?:PROC|PROCEDURE|FUNCTION|TRIGGER)\b/.test(rest)) greedy = true;
      }
    }

    if (up === 'CASE') blockDepth++;
    else if (up === 'BEGIN') {
      const after = masked.substring(pos + 5, pos + 40).toUpperCase();
      if (!/^\s+(?:TRAN|TRANSACTION|DISTRIBUTED|DIALOG|CONVERSATION)\b/.test(after)) blockDepth++;
    } else if (up === 'END') blockDepth = Math.max(0, blockDepth - 1);

    prevTok = up;
  }
  close(sql.length);
  return stmts;
}

function tokenize(sql: string): Set<string> {
  const words = sql
    .toLowerCase()
    // Dấu chấm cũng là dấu ngăn: "c.ma_dt" và "t_c.ma_dt" cùng cho token "ma_dt", nên đổi bí danh không làm giảm độ giống
    .replace(/[()[\]\\,;=+\-*/.]/g, ' ')
    .split(/\s+/)
    .filter(w => w.length > 1 && !['select', 'from', 'where', 'and', 'or', 'as', 'is', 'null', 'in', 'on', 'join', 'inner', 'left', 'group', 'by', 'order', 'top', 'set', 'into', 'go', 'begin', 'end'].includes(w));
  return new Set(words);
}

function jaccardSimilarity(setA: Set<string>, setB: Set<string>): number {
  if (setA.size === 0 || setB.size === 0) return 0;
  let intersection = 0;
  for (const item of setA) {
    if (setB.has(item)) intersection++;
  }
  const union = setA.size + setB.size - intersection;
  return union === 0 ? 0 : intersection / union;
}

function normalizeRoutineType(type: string): string {
  const upper = type.toUpperCase();
  return upper === 'PROC' ? 'PROCEDURE' : upper;
}

function getLineRange(text: string, startIndex: number, endIndex: number): { startLine: number; endLine: number } {
  const beforeStart = text.substring(0, startIndex);
  const startLine = (beforeStart.match(/\n/g) || []).length + 1;
  const chunk = text.substring(startIndex, endIndex);
  const lineCount = (chunk.match(/\n/g) || []).length;
  const endLine = startLine + lineCount;
  return { startLine, endLine };
}

/**
 * Trích xuất toàn bộ các đối tượng (PROCEDURE/PROC/VIEW/FUNCTION/TRIGGER/TABLE)
 * cùng phạm vi vị trí ký tự & số dòng chính xác trong script SQL.
 */
export function extractAllRoutines(sql: string): ParsedRoutine[] {
  if (!sql || !sql.trim()) return [];

  const headerRegex = /^[ \t]*(?:CREATE\s+OR\s+ALTER|CREATE|ALTER)\s+(PROCEDURE|PROC|VIEW|FUNCTION|TRIGGER|TABLE)\s+(?:\[?([a-zA-Z0-9_]+)\]?\.)?\[?([a-zA-Z0-9_#]+)\]?\b/gim;
  const headers: { type: string; schema?: string; name: string; headerStart: number; matchEnd: number }[] = [];

  let m: RegExpExecArray | null;
  while ((m = headerRegex.exec(sql)) !== null) {
    const leadingSpaces = m[0].match(/^[ \t]*/)?.[0].length ?? 0;
    headers.push({
      type: m[1].toUpperCase(),
      schema: m[2] || undefined,
      name: m[3],
      headerStart: m.index + leadingSpaces,
      matchEnd: m.index + m[0].length
    });
  }

  const routines: ParsedRoutine[] = [];
  for (let i = 0; i < headers.length; i++) {
    const cur = headers[i];
    const nextLimit = i + 1 < headers.length ? headers[i + 1].headerStart : sql.length;
    const slice = sql.substring(cur.matchEnd, nextLimit);

    // Tìm dòng GO độc lập gần nhất kết thúc batch của thủ tục (bỏ qua GO nằm trong chú thích/chuỗi)
    const maskedSlice = maskNoise(slice);
    const goMatch = maskedSlice.match(/(?:^|\r?\n)[ \t]*GO\b[^\r\n]*/i);
    let endIndex: number;
    let boundaryConfident = true;
    if (goMatch && goMatch.index !== undefined) {
      endIndex = cur.matchEnd + goMatch.index + goMatch[0].length;
    } else {
      // Không có GO: tự xác định phần thân để không nuốt các câu lệnh đứng sau (GRANT, SELECT, ...)
      const end = findBodyEnd(sql, cur.type, cur.headerStart, cur.matchEnd, nextLimit);
      endIndex = end.endIndex;
      boundaryConfident = end.confident;
    }

    const { startLine, endLine } = getLineRange(sql, cur.headerStart, endIndex);
    routines.push({
      type: cur.type,
      schema: cur.schema,
      name: cur.name,
      headerStart: cur.headerStart,
      endIndex,
      startLine,
      endLine,
      text: sql.substring(cur.headerStart, endIndex).trim(),
      boundaryConfident
    });
  }

  return routines;
}

/**
 * Xác định điểm kết thúc của một đối tượng khi KHÔNG có dòng GO.
 *  - Thân bọc BEGIN ... END: kết thúc tại END tương ứng (đếm lồng nhau, tính cả CASE ... END).
 *  - VIEW/TABLE: kết thúc ở cuối câu lệnh đầu tiên.
 *  - PROC/FUNCTION/TRIGGER không BEGIN: nếu phía sau chỉ có một câu lệnh thì đó là thân; nếu còn nhiều hơn một
 *    câu lệnh thì không thể biết đâu là thân, đâu là câu lệnh riêng => `confident: false`.
 */
function findBodyEnd(
  sql: string,
  type: string,
  headerStart: number,
  matchEnd: number,
  limit: number
): { endIndex: number; confident: boolean } {
  const region = sql.substring(headerStart, limit);
  const masked = maskNoise(region);
  const trimmedEnd = (idx: number) => headerStart + region.substring(0, idx).replace(/\s+$/, '').length;

  if (type === 'VIEW' || type === 'TABLE') {
    const first = splitStatements(region, false)[0];
    return first ? { endIndex: headerStart + first.index + first.length, confident: true } : { endIndex: trimmedEnd(region.length), confident: true };
  }

  // PROC / FUNCTION / TRIGGER: tìm AS đầu tiên ở ngoài ngoặc rồi xem có BEGIN ngay sau không
  let depth = 0;
  let asEnd = -1;
  const re = /[()]|\bAS\b/gi;
  let m: RegExpExecArray | null;
  while ((m = re.exec(masked)) !== null) {
    if (m[0] === '(') depth++;
    else if (m[0] === ')') depth = Math.max(0, depth - 1);
    else if (depth === 0) { asEnd = m.index + m[0].length; break; }
  }
  if (asEnd < 0) return { endIndex: trimmedEnd(region.length), confident: false };

  const afterAs = masked.substring(asEnd);
  const beginMatch = afterAs.match(/^\s*BEGIN\b/i);
  if (beginMatch) {
    let d = 0;
    const tokRe = /\b(?:BEGIN|CASE|END)\b/gi;
    let t: RegExpExecArray | null;
    while ((t = tokRe.exec(afterAs)) !== null) {
      const up = t[0].toUpperCase();
      if (up === 'BEGIN') {
        const tail = afterAs.substring(t.index + 5, t.index + 40).toUpperCase();
        if (!/^\s+(?:TRAN|TRANSACTION|DISTRIBUTED|DIALOG|CONVERSATION)\b/.test(tail)) d++;
      } else if (up === 'CASE') d++;
      else { d--; if (d === 0) {
        let end = asEnd + t.index + 3;
        const semi = masked.substring(end).match(/^[ \t]*;/);
        if (semi) end += semi[0].length;
        return { endIndex: headerStart + end, confident: true };
      } }
    }
    return { endIndex: trimmedEnd(region.length), confident: false }; // BEGIN không có END khớp
  }

  const bodyStatements = splitStatements(afterAs, false);
  if (bodyStatements.length <= 1) return { endIndex: trimmedEnd(region.length), confident: true };
  void matchEnd;
  return { endIndex: trimmedEnd(region.length), confident: false };
}

/**
 * Loại bỏ tiền tố `USE <Database>; GO` nếu AI lỡ chèn vào đầu đoạn code chỉ dành cho 1 thủ tục.
 */
function stripLeadingUseGo(sql: string): string {
  return sql.replace(/^\s*USE\s+\[?[a-zA-Z0-9_]+\]?\s*;?\s*(?:\r?\n\s*GO\b[^\r\n]*)?\s*/i, '').trim();
}

/**
 * Nếu dòng ngay phía trên `headerStart` là một dòng comment `-- ...` đơn lẻ
 * và đoạn code mới cũng bắt đầu bằng `-- ...`, gộp dòng comment đó vào phạm vi thay thế để tránh lặp comment.
 */
function includeSinglePrecedingCommentIfNeeded(original: string, headerStart: number, newBlock: string): number {
  if (!newBlock.trimStart().startsWith('--')) return headerStart;
  const before = original.substring(0, headerStart);
  const match = before.match(/(?:^|\r?\n)([ \t]*--[^\r\n]*\r?\n[ \t]*)$/);
  if (!match) return headerStart;
  const commentOffset = before.length - match[1].length;
  return commentOffset;
}

function buildRoutinePatchResult(
  trimmedOriginal: string,
  replaceStart: number,
  replaceEnd: number,
  replacementBlock: string,
  totalOriginalLines: number,
  routineLabel: string,
  routineName: string
): PatchAnalysisResult {
  const { startLine, endLine } = getLineRange(trimmedOriginal, replaceStart, replaceEnd);
  const originalBlock = trimmedOriginal.substring(replaceStart, replaceEnd).trim();
  const updatedContent =
    trimmedOriginal.substring(0, replaceStart) +
    replacementBlock +
    trimmedOriginal.substring(replaceEnd);
  const changedLinesCount = (replacementBlock.match(/\n/g) || []).length + 1;

  return {
    mode: 'smart-patch',
    foundMatch: true,
    matchType: 'routine',
    routineName,
    startLine,
    endLine,
    totalOriginalLines,
    changedLinesCount,
    originalBlockPreview: originalBlock.substring(0, 120) + (originalBlock.length > 120 ? '...' : ''),
    newBlockPreview: replacementBlock.substring(0, 120) + (replacementBlock.length > 120 ? '...' : ''),
    originalBlockFull: originalBlock,
    newBlockFull: replacementBlock,
    description: `Tìm thấy ${routineLabel} "${routineName}" (dòng ${startLine} - ${endLine}). Chỉ thay thế khối này, giữ nguyên các phần còn lại.`,
    updatedContent
  };
}

export function analyzeAndModifySqlFile(
  originalContent: string,
  newSql: string,
  preferredMode: FileWriteMode = 'smart-patch',
  targetRoutineHint?: string,
  options: PatchOptions = {}
): PatchAnalysisResult {
  const trimmedOriginal = originalContent || '';
  const trimmedNew = newSql.trim();
  const totalOriginalLines = (trimmedOriginal.match(/\n/g) || []).length + 1;
  const threshold = options.threshold ?? DEFAULT_MATCH_THRESHOLD;

  // Append mode
  if (preferredMode === 'append' || !trimmedOriginal.trim()) {
    const separator = trimmedOriginal.trim()
      ? '\n\n-- Bổ sung bởi BRAVO SQL Agent\n'
      : '';
    const updatedContent = trimmedOriginal.trim()
      ? trimmedOriginal.trimEnd() + separator + trimmedNew + '\n'
      : trimmedNew + '\n';

    const addedLines = (trimmedNew.match(/\n/g) || []).length + 1;
    return {
      mode: 'append',
      foundMatch: true,
      matchType: 'append',
      startLine: totalOriginalLines + (trimmedOriginal.trim() ? 2 : 0),
      endLine: totalOriginalLines + (trimmedOriginal.trim() ? 2 : 0) + addedLines - 1,
      totalOriginalLines,
      changedLinesCount: addedLines,
      originalBlockPreview: '',
      newBlockPreview: trimmedNew.substring(0, 150) + (trimmedNew.length > 150 ? '...' : ''),
      originalBlockFull: '',
      newBlockFull: trimmedNew,
      description: `Ghi nối tiếp ${addedLines} dòng vào cuối file, giữ nguyên nội dung hiện tại.`,
      updatedContent
    };
  }

  // Replace all mode
  if (preferredMode === 'replace-all') {
    const newLines = (trimmedNew.match(/\n/g) || []).length + 1;
    return {
      mode: 'replace-all',
      foundMatch: true,
      matchType: 'replace-all',
      startLine: 1,
      endLine: newLines,
      totalOriginalLines,
      changedLinesCount: newLines,
      originalBlockPreview: trimmedOriginal.substring(0, 150) + (trimmedOriginal.length > 150 ? '...' : ''),
      newBlockPreview: trimmedNew.substring(0, 150) + (trimmedNew.length > 150 ? '...' : ''),
      originalBlockFull: trimmedOriginal,
      newBlockFull: trimmedNew,
      description: `Ghi đè toàn bộ file (${totalOriginalLines} dòng cũ -> ${newLines} dòng mới).`,
      updatedContent: trimmedNew + '\n'
    };
  }

  // Smart patch mode: so khớp theo tên đối tượng, rồi theo độ tương đồng token; không dùng cây cú pháp.
  // 0a. Khoảng dòng do người dùng chỉ định: vị trí chắc chắn nhất.
  if (options.lineRange) {
    const lines = trimmedOriginal.split('\n');
    const { start, end } = options.lineRange;
    if (Number.isInteger(start) && Number.isInteger(end) && start >= 1 && end >= start && end <= lines.length) {
      const before = lines.slice(0, start - 1).join('\n');
      const target = lines.slice(start - 1, end).join('\n');
      const after = lines.slice(end).join('\n');
      const updatedContent = [before, trimmedNew, after].filter((p, i) => i === 1 || p.length > 0).join('\n');
      const changedLinesCount = (trimmedNew.match(/\n/g) || []).length + 1;
      return {
        mode: 'smart-patch',
        foundMatch: true,
        matchType: 'line-range',
        startLine: start,
        endLine: end,
        totalOriginalLines,
        changedLinesCount,
        originalBlockPreview: target.substring(0, 120) + (target.length > 120 ? '...' : ''),
        newBlockPreview: trimmedNew.substring(0, 120) + (trimmedNew.length > 120 ? '...' : ''),
        originalBlockFull: target,
        newBlockFull: trimmedNew,
        description: `Thay đúng các dòng ${start} - ${end} theo chỉ định của người dùng.`,
        updatedContent
      };
    }
  }

  const origRoutines = extractAllRoutines(trimmedOriginal);
  const newRoutines = extractAllRoutines(trimmedNew);

  // 0b. Đánh dấu trong file: `-- AI:REPLACE:<tên>:START` ... `-- AI:REPLACE:<tên>:END`.
  const markerName = (targetRoutineHint || newRoutines[0]?.name || '').toLowerCase();
  if (markerName) {
    const markerRe = /^[ \t]*--[ \t]*AI:REPLACE:([\w.#$]+):(START|END)[ \t]*$/gim;
    let start: RegExpExecArray | null = null;
    let end: RegExpExecArray | null = null;
    let mk: RegExpExecArray | null;
    while ((mk = markerRe.exec(trimmedOriginal)) !== null) {
      if (mk[1].toLowerCase() !== markerName) continue;
      if (mk[2].toUpperCase() === 'START' && !start) start = mk;
      else if (mk[2].toUpperCase() === 'END' && start && !end) end = mk;
    }
    if (start && end) {
      const innerStart = start.index + start[0].length;
      const innerEnd = end.index;
      const replacement = '\n' + trimmedNew + '\n';
      const updatedContent = trimmedOriginal.substring(0, innerStart) + replacement + trimmedOriginal.substring(innerEnd);
      const target = trimmedOriginal.substring(innerStart, innerEnd).trim();
      const range = getLineRange(trimmedOriginal, innerStart, innerEnd);
      return {
        mode: 'smart-patch',
        foundMatch: true,
        matchType: 'marker',
        routineName: markerName,
        startLine: range.startLine + 1,
        endLine: range.endLine,
        totalOriginalLines,
        changedLinesCount: (trimmedNew.match(/\n/g) || []).length + 1,
        originalBlockPreview: target.substring(0, 120) + (target.length > 120 ? '...' : ''),
        newBlockPreview: trimmedNew.substring(0, 120) + (trimmedNew.length > 120 ? '...' : ''),
        originalBlockFull: target,
        newBlockFull: trimmedNew,
        description: `Thay phần nằm giữa hai dòng đánh dấu AI:REPLACE:${markerName} (dòng ${range.startLine + 1} - ${range.endLine}); dòng đánh dấu được giữ nguyên.`,
        updatedContent
      };
    }
  }

  if (newRoutines.length > 0 && origRoutines.length > 0) {
    // Tìm đối tượng cùng tên nhưng không xác định được ranh giới: không đoán, nối cuối file để không mất mã.
    const ambiguous = newRoutines
      .map(nr => origRoutines.find(or => or.name.toLowerCase() === nr.name.toLowerCase()))
      .filter((r): r is ParsedRoutine => Boolean(r))
      .find(r => !r.boundaryConfident);
    if (ambiguous) {
      return appendResult(
        trimmedOriginal,
        trimmedNew,
        totalOriginalLines,
        `Tìm thấy "${ambiguous.name}" (dòng ${ambiguous.startLine}) nhưng không có GO kết thúc và phía sau còn câu lệnh khác, nên không chắc ranh giới. ` +
          `Để không làm mất mã, nối vào cuối file. Hãy thêm GO sau đối tượng, bao đoạn cần thay bằng "-- AI:REPLACE:${ambiguous.name}:START/END", hoặc chỉ định khoảng dòng.`,
        'ambiguous'
      );
    }
  }

  if (newRoutines.length > 0 && origRoutines.length > 0) {
    // 1. Nếu có targetRoutineHint rõ ràng (VD: sp_BaoCaoDoanhThuTheoDoiTuong) và tồn tại ở cả file gốc & kết quả AI:
    //    tự động trích xuất riêng khối thủ tục mục tiêu đó để vá chính xác, kể cả khi AI trả về thừa thủ tục khác.
    if (targetRoutineHint) {
      const hintLower = targetRoutineHint.toLowerCase();
      const hintedNew = newRoutines.find(r => r.name.toLowerCase() === hintLower);
      const hintedOrig = origRoutines.find(r => r.name.toLowerCase() === hintLower);
      if (hintedNew && hintedOrig) {
        const replaceStart = includeSinglePrecedingCommentIfNeeded(trimmedOriginal, hintedOrig.headerStart, hintedNew.text);
        return buildRoutinePatchResult(
          trimmedOriginal,
          replaceStart,
          hintedOrig.endIndex,
          hintedNew.text,
          totalOriginalLines,
          hintedOrig.type,
          hintedOrig.name
        );
      }
    }

    // 2. Nếu AI trả về đúng 1 thủ tục (trường hợp chuẩn)
    if (newRoutines.length === 1) {
      const targetNew = newRoutines[0];
      const matchedOrig =
        origRoutines.find(
          r => r.name.toLowerCase() === targetNew.name.toLowerCase() &&
            normalizeRoutineType(r.type) === normalizeRoutineType(targetNew.type)
        ) ||
        origRoutines.find(r => r.name.toLowerCase() === targetNew.name.toLowerCase());

      if (matchedOrig) {
        const cleanedNewBlock = stripLeadingUseGo(trimmedNew);
        const replaceStart = includeSinglePrecedingCommentIfNeeded(trimmedOriginal, matchedOrig.headerStart, cleanedNewBlock);
        return buildRoutinePatchResult(
          trimmedOriginal,
          replaceStart,
          matchedOrig.endIndex,
          cleanedNewBlock,
          totalOriginalLines,
          matchedOrig.type,
          matchedOrig.name
        );
      }
    }

    // 3. Nếu AI trả về nhiều thủ tục cùng khớp trong file gốc (không có hint đơn lẻ):
    //    thay thế toàn bộ dải thủ tục khớp nhau thay vì nhồi tất cả vào thủ tục đầu tiên.
    const matchedOrigPairs = newRoutines
      .map(nr => origRoutines.find(or => or.name.toLowerCase() === nr.name.toLowerCase()))
      .filter((r): r is ParsedRoutine => Boolean(r));

    if (matchedOrigPairs.length >= 2) {
      const firstOrig = matchedOrigPairs.reduce((a, b) => (a.headerStart < b.headerStart ? a : b));
      const lastOrig = matchedOrigPairs.reduce((a, b) => (a.endIndex > b.endIndex ? a : b));
      const hasUseHeader = /^\s*USE\s+\[?[a-zA-Z0-9_]+\]?/i.test(trimmedNew);
      const replaceStart = hasUseHeader && /^\s*USE\s+/i.test(trimmedOriginal)
        ? 0
        : includeSinglePrecedingCommentIfNeeded(trimmedOriginal, firstOrig.headerStart, trimmedNew);
      const namesLabel = matchedOrigPairs.map(r => r.name).join(', ');
      return buildRoutinePatchResult(
        trimmedOriginal,
        replaceStart,
        lastOrig.endIndex,
        trimmedNew,
        totalOriginalLines,
        'nhiều thủ tục',
        namesLabel
      );
    }
  }

  // Đối tượng có tên (thủ tục, view, hàm...) mà không khớp tên nào trong file là đối tượng MỚI: không đoán theo độ giống
  // (hai thủ tục khác tên nhưng cùng bảng, cùng cột sẽ giống nhau mà không phải một), nối cuối file.
  if (newRoutines.length > 0) {
    const names = newRoutines.map(r => r.name).join(', ');
    return appendResult(
      trimmedOriginal,
      trimmedNew,
      totalOriginalLines,
      `Đối tượng "${names}" chưa có trong file (so theo tên) nên được coi là đối tượng mới và nối vào cuối file, không thay theo độ giống.`,
      'none'
    );
  }

  // Fallback: so khớp theo CÂU LỆNH (không phải theo khối cách nhau bởi GO/dòng trống) bằng độ tương đồng token (Jaccard).
  // Ứng viên là từng câu lệnh cấp cao nhất nên một ứng viên không bao giờ gồm hai câu lệnh khác nhau;
  // file không có GO hay dòng trống vẫn không bị mất câu lệnh liền kề.
  const blocks = splitStatements(trimmedOriginal, false).map(s => ({ index: s.index, length: s.length, text: s.text }));
  const newTokens = tokenize(trimmedNew);
  let bestMatch: { index: number; length: number; score: number; text: string } | null = null;

  for (const block of blocks) {
    const blockTokens = tokenize(block.text);
    const score = jaccardSimilarity(newTokens, blockTokens);

    if (score >= threshold && (!bestMatch || score > bestMatch.score)) {
      bestMatch = {
        index: block.index,
        length: block.length,
        score,
        text: block.text
      };
    }
  }

  if (bestMatch) {
    const { startLine, endLine } = getLineRange(trimmedOriginal, bestMatch.index, bestMatch.index + bestMatch.length);
    const updatedContent = trimmedOriginal.substring(0, bestMatch.index) + trimmedNew + trimmedOriginal.substring(bestMatch.index + bestMatch.length);
    const changedLinesCount = (trimmedNew.match(/\n/g) || []).length + 1;

    return {
      mode: 'smart-patch',
      foundMatch: true,
      matchType: 'query',
      startLine,
      endLine,
      totalOriginalLines,
      changedLinesCount,
      originalBlockPreview: bestMatch.text.substring(0, 120) + (bestMatch.text.length > 120 ? '...' : ''),
      newBlockPreview: trimmedNew.substring(0, 120) + (trimmedNew.length > 120 ? '...' : ''),
      originalBlockFull: bestMatch.text,
      newBlockFull: trimmedNew,
      description: `Khớp khối truy vấn tại dòng ${startLine} - ${endLine} (tương đồng ${Math.round(bestMatch.score * 100)}%). Chỉ thay thế đoạn này.`,
      updatedContent
    };
  }

  return appendResult(
    trimmedOriginal,
    trimmedNew,
    totalOriginalLines,
    'Không tìm thấy khối tương ứng trong file. Tự động nối vào cuối file.',
    'none'
  );
}

function appendResult(
  original: string,
  newSql: string,
  totalOriginalLines: number,
  description: string,
  matchType: 'none' | 'ambiguous'
): PatchAnalysisResult {
  const separator = original.trim() ? '\n\n-- Bổ sung bởi BRAVO SQL Agent\n' : '';
  const updatedContent = original.trimEnd() + separator + newSql + '\n';
  const addedLines = (newSql.match(/\n/g) || []).length + 1;

  return {
    mode: 'smart-patch',
    foundMatch: false,
    matchType,
    startLine: totalOriginalLines + 2,
    endLine: totalOriginalLines + 2 + addedLines - 1,
    totalOriginalLines,
    changedLinesCount: addedLines,
    originalBlockPreview: '',
    newBlockPreview: newSql.substring(0, 120) + (newSql.length > 120 ? '...' : ''),
    originalBlockFull: '',
    newBlockFull: newSql,
    description,
    updatedContent
  };
}
