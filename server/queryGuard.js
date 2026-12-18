/**
 * BRAVO SQL Agent — Safety Sandbox & Query Guard
 *
 * Hai lớp kiểm tra:
 *  1. Danh sách lệnh bị cấm tuyệt đối (DROP DATABASE, xp_cmdshell, ...).
 *  2. Phân loại rủi ro để máy chủ quyết định có được tự chạy hay không:
 *       'read'   — chỉ đọc;
 *       'temp'   — chỉ ghi vào bảng tạm (#x) hoặc biến bảng (@x);
 *       'modify' — thay đổi dữ liệu, cấu trúc hoặc gọi thủ tục (bắt buộc người dùng xác nhận).
 *
 * Việc phân loại chạy trên mã đã bỏ chú thích và nội dung chuỗi, nên ký hiệu nằm trong chú thích
 * hay trong chuỗi không đổi kết quả. Lọc theo từ khóa không thể kín tuyệt đối; lớp bảo vệ cuối cùng
 * là dùng tài khoản SQL chỉ đọc cho kết nối (xem README).
 */

const FORBIDDEN_PATTERNS = [
  /\bDROP\s+DATABASE\b/i,
  /\bALTER\s+DATABASE\b/i,
  /\bSHUTDOWN\b/i,
  /\bxp_cmdshell\b/i,
  /\bsp_configure\b/i,
  /\bEXEC(?:UTE)?\s+xp_/i,
  /\bEXEC(?:UTE)?\s+sp_addlogin\b/i,
  /\bEXEC(?:UTE)?\s+sp_droplogin\b/i,
  /\bEXEC(?:UTE)?\s+sp_password\b/i,
  /\bapp_users\b/i
];

/**
 * Bỏ chú thích (-- và khối lồng nhau) thành một khoảng trắng và rỗng hóa nội dung chuỗi '...'.
 * Thay bằng khoảng trắng (không phải chuỗi rỗng) để `DROP/**\/DATABASE` không dính thành `DROPDATABASE`.
 */
export function stripNoise(sql) {
  let out = '';
  let i = 0;
  const n = sql.length;
  while (i < n) {
    const ch = sql[i];
    const next = sql[i + 1];
    if (ch === '-' && next === '-') {
      while (i < n && sql[i] !== '\n') i++;
      out += ' ';
    } else if (ch === '/' && next === '*') {
      let depth = 1;
      i += 2;
      while (i < n && depth > 0) {
        if (sql[i] === '/' && sql[i + 1] === '*') { depth++; i += 2; }
        else if (sql[i] === '*' && sql[i + 1] === '/') { depth--; i += 2; }
        else i++;
      }
      out += ' ';
    } else if (ch === "'") {
      i++;
      while (i < n) {
        if (sql[i] === "'" && sql[i + 1] === "'") { i += 2; continue; }
        if (sql[i] === "'") { i++; break; }
        i++;
      }
      out += "''";
    } else {
      out += ch;
      i++;
    }
  }
  return out;
}

const TARGET = '([\\w\\[\\]\\."#@]+)';
// Mỗi mẫu bắt tên đối tượng bị ghi; đối tượng bắt đầu bằng # hoặc @ là tạm thời.
const WRITE_PATTERNS = [
  new RegExp(`\\bINSERT\\s+(?:INTO\\s+)?${TARGET}`, 'gi'),
  new RegExp(`\\bUPDATE\\s+(?!STATISTICS\\b)${TARGET}`, 'gi'),
  new RegExp(`\\bDELETE\\s+(?:FROM\\s+)?${TARGET}`, 'gi'),
  new RegExp(`\\bMERGE\\s+(?:INTO\\s+)?${TARGET}`, 'gi'),
  new RegExp(`\\bTRUNCATE\\s+TABLE\\s+${TARGET}`, 'gi'),
  new RegExp(`\\bDROP\\s+TABLE\\s+(?:IF\\s+EXISTS\\s+)?${TARGET}`, 'gi'),
  new RegExp(`\\bCREATE\\s+TABLE\\s+${TARGET}`, 'gi'),
  new RegExp(`\\bALTER\\s+TABLE\\s+${TARGET}`, 'gi'),
  new RegExp(`\\bINTO\\s+${TARGET}`, 'gi') // SELECT ... INTO x
];
// Các lệnh luôn coi là thay đổi hệ thống hoặc có tác dụng phụ không kiểm soát được.
const ALWAYS_MODIFY = /\b(?:EXEC(?:UTE)?|GRANT|REVOKE|DENY|BACKUP|RESTORE|RECONFIGURE|DBCC|OPENROWSET|OPENQUERY|OPENDATASOURCE|BULK|KILL|(?:ALTER|CREATE|DROP)\s+(?:DATABASE|VIEW|PROCEDURE|PROC|FUNCTION|TRIGGER|INDEX|SCHEMA|USER|LOGIN|ROLE|TYPE|SEQUENCE|SYNONYM))\b/i;

/**
 * Phân loại một đoạn SQL.
 * @returns {{ risk: 'read'|'temp'|'modify', reasons: string[] }}
 */
export function classifySql(sql) {
  const code = stripNoise(String(sql || ''));
  const reasons = [];
  let sawTemp = false;

  const always = code.match(ALWAYS_MODIFY);
  if (always) reasons.push(`lệnh ${always[0].toUpperCase().replace(/\s+/g, ' ')}`);

  for (const pattern of WRITE_PATTERNS) {
    pattern.lastIndex = 0;
    let m;
    while ((m = pattern.exec(code)) !== null) {
      const target = m[1].replace(/[\[\]"]/g, '');
      if (target.startsWith('#') || target.startsWith('@')) {
        sawTemp = true;
      } else {
        const verb = m[0].trim().split(/\s+/)[0].toUpperCase();
        reasons.push(`${verb} vào đối tượng ${target}`);
      }
    }
  }

  if (reasons.length) return { risk: 'modify', reasons: [...new Set(reasons)] };
  return { risk: sawTemp ? 'temp' : 'read', reasons: [] };
}

export function validateQuerySafety(sql) {
  if (!sql || typeof sql !== 'string') {
    return { safe: false, error: 'Câu lệnh truy vấn trống hoặc không hợp lệ.' };
  }

  const clean = stripNoise(sql);

  for (const pattern of FORBIDDEN_PATTERNS) {
    if (pattern.test(clean)) {
      return {
        safe: false,
        error: `Phát hiện câu lệnh bị cấm vì lý do an toàn bảo mật: ${pattern.source.replace(/\\b/g, '')}`
      };
    }
  }

  const { risk, reasons } = classifySql(sql);

  return {
    safe: true,
    risk,
    reasons,
    isReadOnly: risk === 'read',
    cleanSql: clean
  };
}
