/**
 * Lấy phần mã SQL từ tin nhắn của người dùng: ưu tiên khối ```sql ... ```, nếu không thì bỏ lệnh gạch chéo ở đầu
 * (ví dụ "/optimize SELECT ...") rồi coi cả phần còn lại là SQL khi nó bắt đầu bằng một từ khóa câu lệnh.
 * Không chắc là SQL thì trả về chuỗi rỗng để người dùng tự dán.
 */
export function extractSqlFromText(text: string): string {
  const fenced = text.match(/```(?:sql|tsql)?\s*\n([\s\S]*?)```/i);
  if (fenced && fenced[1].trim()) return fenced[1].trim();
  const body = text.replace(/^\s*\/\w+\s+/, '').trim();
  return /^(SELECT|WITH|DECLARE|SET|USE|IF|INSERT|UPDATE|DELETE|CREATE|ALTER|EXEC)\b/i.test(body) ? body : '';
}
