// Đọc/ghi file .sql thật qua File System Access API, có chặn các trường hợp làm hỏng file.

async function readBytes(handle: any): Promise<Uint8Array | null> {
  if (typeof handle?.getFile !== 'function') return null;
  try {
    return new Uint8Array(await (await handle.getFile()).arrayBuffer());
  } catch {
    return null;
  }
}

const decode = (bytes: Uint8Array) => new TextDecoder('utf-8').decode(bytes); // tự bỏ BOM, giữ nguyên CRLF

/** Nội dung đang nằm trên đĩa; null nếu không đọc được (không có quyền, không có handle). */
export async function readFromDisk(handle: any): Promise<string | null> {
  const bytes = await readBytes(handle);
  return bytes === null ? null : decode(bytes);
}

/** Ghi rồi đọc lại để chắc chắn. Ném lỗi nếu không ghi được hoặc ghi sẽ làm hỏng mã hóa của file. */
export async function writeToDisk(handle: any, content: string): Promise<void> {
  const current = await readBytes(handle);
  let bom = '';
  if (current) {
    const utf16 = (current[0] === 0xff && current[1] === 0xfe) || (current[0] === 0xfe && current[1] === 0xff);
    if (utf16 || decode(current).includes('�')) {
      throw new Error('File không phải UTF-8 (ví dụ UTF-16 hoặc ANSI). Hãy lưu lại file dạng UTF-8 rồi đính kèm lại.');
    }
    if (current[0] === 0xef && current[1] === 0xbb && current[2] === 0xbf) bom = '﻿';
  }

  const writable = await handle.createWritable();
  await writable.write(bom + content.replace(/^﻿/, ''));
  await writable.close();

  const back = await readFromDisk(handle);
  if (back !== null && back !== content.replace(/^﻿/, '')) {
    throw new Error('Nội dung đọc lại không khớp với nội dung vừa ghi.');
  }
}
