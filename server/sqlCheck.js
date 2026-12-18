// Kiểm tra câu lệnh với cơ sở dữ liệu thật mà KHÔNG thực thi: bắt sai tên bảng, tên cột, GROUP BY, cú pháp.
//  - Câu lệnh thường: biên dịch với SET NOEXEC ON (cột, cú pháp) rồi SET SHOWPLAN_XML ON (tên bảng).
//  - Thủ tục: tạo thử thành thủ tục tạm #... trong tempdb (cả lô là thân thủ tục nên không lệnh nào chạy).
import { execFile } from 'node:child_process';
import { promisify } from 'node:util';
import { writeFile, unlink } from 'node:fs/promises';
import os from 'node:os';
import path from 'node:path';
import { validateQuerySafety, stripNoise } from './queryGuard.js';
import { resolveLocalSqliteDbPath } from './sqliteEngine.js';
import { getEngineConfig, executeQuery } from './sqlEngine.js';

const execFileAsync = promisify(execFile);

// Lệnh có thể tắt chế độ chỉ biên dịch, hoặc là lệnh riêng của sqlcmd: không kiểm tra, không gửi đi.
const UNSAFE_FOR_CHECK = /\b(NOEXEC|SHOWPLAN\w*|PARSEONLY|FMTONLY)\b/i;
const SQLCMD_DIRECTIVE = /^\s*(?::|!!|(?:EXIT|QUIT|RESET|LIST|ED)\b)/im;
// sqlcmd tách lô ở mọi dòng bắt đầu bằng GO (kể cả 'GO 5', 'GO -- ghi chú').
const BATCH_SEPARATOR = /^\s*GO\b.*$/im;
const PROC_HEADER = /^[ \t]*(?:CREATE\s+(?:OR\s+ALTER\s+)?|ALTER\s+)PROC(?:EDURE)?\s+(?:(?:\[[^\]]+\]|\w+)\.)?(?:\[[^\]]+\]|\w+)/im;

export function extractSqlErrors(output) {
  const found = [];
  const re = /Msg\s+(\d+),\s+Level\s+(\d+),\s+State\s+\d+[^\r\n]*\r?\n([^\r\n]*)/g;
  let m;
  while ((m = re.exec(output)) !== null) {
    if (Number(m[2]) >= 11) found.push({ number: Number(m[1]), message: m[3].trim() });
  }
  return found;
}

/** Thân lô chứa thủ tục, đổi tên thành thủ tục tạm; null nếu không nhận ra phần đầu thủ tục. */
export function toTempProcedureBatch(sql) {
  const batch = sql.split(BATCH_SEPARATOR).find((b) => PROC_HEADER.test(b));
  if (!batch) return null;
  const start = batch.search(PROC_HEADER);
  return batch.slice(start).replace(PROC_HEADER, `CREATE PROCEDURE #kiem_tra_${Date.now() % 1000000}`);
}

// Chỉ kết luận "không lỗi" khi thấy dấu này: sqlcmd hết giờ có thể thoát mã 0 mà chưa biên dịch gì.
const DONE_MARK = 'BRAVO_CHECK_DONE';

async function compile(body, cfg, turnOff = '') {
  const script = `${body}\nGO\n${turnOff}\nGO\nPRINT '${DONE_MARK}';\n`;
  const file = path.join(os.tmpdir(), `bravo_check_${process.pid}_${Math.random().toString(36).slice(2)}.sql`);
  await writeFile(file, '﻿' + script, 'utf8');
  try {
    const args = ['-S', cfg.server, '-d', cfg.database, '-f', '65001', '-X1', '-x', '-l', '8', '-t', '8', '-b', '-i', file];
    if (cfg.authMode === 'sql' && cfg.user) args.push('-U', cfg.user, '-P', cfg.password || '');
    else args.push('-E');
    try {
      const { stdout } = await execFileAsync('sqlcmd', args, { encoding: 'utf8', timeout: 12000, maxBuffer: 20 * 1024 * 1024 });
      const errors = extractSqlErrors(stdout);
      return errors.length || stdout.includes(DONE_MARK) ? { errors } : { errors, failed: true };
    } catch (err) {
      const errors = extractSqlErrors(`${err.stdout || ''}\n${err.stderr || ''}`);
      // Không có mã lỗi SQL (mất kết nối, quá thời gian...): coi như chưa kiểm tra được, không kết luận câu lệnh sai.
      return errors.length ? { errors } : { errors: [], failed: true };
    }
  } finally {
    await unlink(file).catch(() => {});
  }
}

/** Bảng do chính script tạo ra (CREATE TABLE/VIEW, SELECT ... INTO) thì chưa tồn tại lúc biên dịch: không phải lỗi. */
function createdInScript(code, message) {
  const name = (/'([^']+)'/.exec(message)?.[1] || '').split('.').pop().replace(/[^\w]/g, '');
  return Boolean(name) && new RegExp(`(?:CREATE\\s+(?:TABLE|VIEW)\\s+|(?<!INSERT\\s)\\bINTO\\s+)(?:\\[?\\w+\\]?\\.)?\\[?${name}\\]?\\b`, 'i').test(code);
}

const describe = (e) => `Msg ${e.number}: ${e.message}`;

// Lỗi về tên, cú pháp chỉ trích dẫn tên đối tượng. Lỗi lúc chạy (chuyển kiểu, cắt chuỗi...) có thể trích giá trị
// dữ liệu, trong khi thông báo được gửi cho mô hình để sửa: che phần trong dấu nháy.
const NAME_ERRORS = new Set([102, 104, 156, 207, 208, 209, 213, 1038, 4104, 8120, 8127]);
export function hideDataValues(message) {
  const number = Number(/Msg\s+(\d+)/.exec(message)?.[1]);
  return NAME_ERRORS.has(number) ? message : message.replace(/'[^']*'/g, "'…'");
}

export async function checkSql(rawSql, config = {}) {
  const skipped = (reason) => ({ ok: true, checked: false, reason });
  if (resolveLocalSqliteDbPath(config.database)) return skipped('Tệp SQLite: chỉ phát hiện lỗi khi chạy.');
  if (!validateQuerySafety(rawSql).safe) return skipped('Câu lệnh bị chặn bởi bộ lọc an toàn.');
  const code = stripNoise(rawSql);
  if (UNSAFE_FOR_CHECK.test(code) || SQLCMD_DIRECTIVE.test(rawSql)) return skipped('Câu lệnh chứa chỉ thị không kiểm tra được.');

  const cfg = getEngineConfig(config);
  const isProcedure = /\b(?:CREATE|ALTER)\s+PROC(?:EDURE)?\b/i.test(code);
  // Lệnh đổi dữ liệu/cấu trúc không gửi lên máy chủ, kể cả để biên dịch: ứng dụng đã buộc người dùng xác nhận khi chạy.
  if (!isProcedure && validateQuerySafety(rawSql).risk === 'modify') return skipped('Lệnh thay đổi dữ liệu: chỉ kiểm tra khi người dùng chạy thử.');
  if (isProcedure) {
    const batch = toTempProcedureBatch(rawSql);
    if (!batch) return skipped('Không nhận ra phần đầu thủ tục.');
    const res = await compile(batch, cfg);
    if (res.failed) return skipped('Không kết nối được để kiểm tra.');
    return res.errors.length ? { ok: false, checked: true, errorMessage: describe(res.errors[0]) } : { ok: true, checked: true };
  }

  const noexec = await compile(`SET NOEXEC ON;\nGO\nSET NOCOUNT ON;\n${rawSql}`, cfg, 'SET NOEXEC OFF;');
  if (noexec.failed) return skipped('Không kết nối được để kiểm tra.');
  if (noexec.errors.length) return { ok: false, checked: true, errorMessage: describe(noexec.errors[0]) };

  // NOEXEC bỏ qua bảng không tồn tại; SHOWPLAN báo 208. Bảng tạm tạo trong cùng lô cũng báo 208 nên bỏ qua tên '#'.
  const plan = await compile(`SET SHOWPLAN_XML ON;\nGO\n${rawSql}`, cfg, 'SET SHOWPLAN_XML OFF;');
  const missing = plan.errors.find((e) => e.number === 208 && !/'#/.test(e.message) && !createdInScript(code, e.message));
  if (missing) return { ok: false, checked: true, errorMessage: describe(missing) };
  if (plan.failed) return skipped('Không kết nối được để kiểm tra.');

  // Câu lệnh dùng bảng tạm: SQL Server hoãn kiểm tra cột đến lúc chạy. Loại này (chỉ đọc + bảng #tạm) ứng dụng
  // vốn tự chạy, nên chạy thử để bắt lỗi; kết quả bỏ đi.
  if (validateQuerySafety(rawSql).risk === 'temp') {
    const run = await executeQuery(rawSql, { ...cfg, timeoutMs: 10000 }, { mode: 'auto' });
    if (run.status === 'error' && /Msg\s+\d+/.test(run.errorMessage || '')) {
      return { ok: false, checked: true, errorMessage: hideDataValues(run.errorMessage.replace(/,\s*Server [^,]+,/g, ',').replace(/\s+/g, ' ').trim()) };
    }
  }
  return { ok: true, checked: true };
}
