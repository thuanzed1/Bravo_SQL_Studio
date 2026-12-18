import type { AiProvider } from '../types';
import { getAiKeyStatus, saveAiKeys } from './backendApi';

const CONFIG_KEY = 'bravo_sql_ai_config';
const PROVIDER_KEYS = 'bravo_provider_keys_v1';
const KEYED: AiProvider[] = ['claude', 'openai', 'gemini'];

/**
 * Các bản trước lưu khóa API trong localStorage của trình duyệt (bravo_sql_ai_config, bravo_provider_keys_v1).
 * Hàm này chuyển một lần các khóa đó lên máy chủ nội bộ rồi xóa khỏi trình duyệt. Chỉ xóa sau khi máy chủ xác nhận đã lưu;
 * nếu máy chủ chưa chạy thì giữ nguyên và thử lại ở lần mở sau. Không ghi đè khóa đã có sẵn ở máy chủ.
 * Trả danh sách nhà cung cấp đã chuyển.
 */
export async function migrateLegacyKeysToServer(): Promise<AiProvider[]> {
  const found: Partial<Record<AiProvider, string>> = {};
  let config: any = null;
  let providerMap: Record<string, string> = {};
  try {
    const rawCfg = localStorage.getItem(CONFIG_KEY);
    config = rawCfg ? JSON.parse(rawCfg) : null;
    const rawMap = localStorage.getItem(PROVIDER_KEYS);
    providerMap = rawMap ? JSON.parse(rawMap) : {};
  } catch {
    return [];
  }
  if (config?.apiKey && KEYED.includes(config.provider)) found[config.provider as AiProvider] = String(config.apiKey);
  for (const p of KEYED) {
    const v = providerMap?.[p];
    if (typeof v === 'string' && v.trim() && !found[p]) found[p] = v;
  }
  const hasLegacy = Object.keys(found).length > 0 || (config && 'apiKey' in config) || localStorage.getItem(PROVIDER_KEYS) !== null;
  if (!hasLegacy) return [];

  const status = await getAiKeyStatus();
  if (!status) return []; // máy chủ chưa sẵn sàng: giữ nguyên, thử lại lần sau

  const migrated: AiProvider[] = [];
  for (const p of KEYED) {
    const key = found[p];
    if (!key || !key.trim()) continue;
    if (status[p]?.configured) continue; // máy chủ đã có khóa: không ghi đè
    const res = await saveAiKeys(p, key);
    if (!res.ok) return migrated; // lưu lỗi: không xóa gì ở trình duyệt
    migrated.push(p);
  }

  // Mọi khóa cũ đã nằm ở máy chủ (vừa chuyển hoặc có sẵn): xóa khỏi trình duyệt
  try {
    if (config && 'apiKey' in config) {
      delete config.apiKey;
      localStorage.setItem(CONFIG_KEY, JSON.stringify(config));
    }
    localStorage.removeItem(PROVIDER_KEYS);
  } catch {
    // ignore
  }
  return migrated;
}
