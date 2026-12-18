// Cổng gọi mô hình AI nằm ở máy chủ: khóa API chỉ ở đây, trình duyệt không nhìn thấy và không gọi thẳng nhà cung cấp.
//
// Khóa lấy từ (ưu tiên từ trên xuống):
//   1. tệp server/.ai_keys.json (ghi qua PUT /api/ai/keys; đã loại khỏi git; đặt quyền 0600 nếu hệ điều hành hỗ trợ)
//   2. biến môi trường CLAUDE_API_KEY / ANTHROPIC_API_KEY, OPENAI_API_KEY, GEMINI_API_KEY (có thể nhiều khóa, ngăn cách dấu phẩy)
// Không có API nào trả khóa về giao diện; chỉ trả số lượng và 4 ký tự cuối.
//
// Địa chỉ nhà cung cấp là cố định hoặc do biến môi trường của máy chủ quyết định (ANTHROPIC_BASE_URL / CLAUDE_BASE_URL,
// OPENAI_BASE_URL, GEMINI_BASE_URL), không nhận từ giao diện, để khóa không thể bị gửi tới địa chỉ lạ. Riêng Ollama không dùng khóa
// nên cho đặt địa chỉ từ giao diện.
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const keysFile = () => process.env.AI_KEYS_FILE || path.join(__dirname, '.ai_keys.json');

export class AiGatewayError extends Error {
  constructor(status, message, code) {
    super(message);
    this.status = status;
    this.code = code || 'AI_ERROR';
  }
}

const trimUrl = (u) => String(u).replace(/\/+$/, '');

export function providerTable() {
  return {
    claude: {
      kind: 'anthropic',
      label: 'Claude (Anthropic)',
      baseUrl: trimUrl(process.env.CLAUDE_BASE_URL || process.env.ANTHROPIC_BASE_URL || 'https://api.anthropic.com/v1'),
      envKeys: ['CLAUDE_API_KEY', 'ANTHROPIC_API_KEY'],
      defaultModel: 'claude-sonnet-4-6',
      fallbackModels: ['claude-sonnet-4-6', 'claude-haiku-4-5', 'claude-opus-4-6', 'claude-sonnet-4-5'],
      sticky: true
    },
    openai: {
      kind: 'openai',
      label: 'OpenAI',
      baseUrl: trimUrl(process.env.OPENAI_BASE_URL || 'https://api.openai.com/v1'),
      envKeys: ['OPENAI_API_KEY'],
      defaultModel: 'gpt-4o-mini',
      fallbackModels: ['gpt-4o-mini'],
      sticky: false
    },
    gemini: {
      kind: 'gemini',
      label: 'Google Gemini',
      baseUrl: trimUrl(process.env.GEMINI_BASE_URL || 'https://generativelanguage.googleapis.com/v1beta'),
      envKeys: ['GEMINI_API_KEY'],
      defaultModel: 'gemini-3.5-flash'
    },
    ollama: { kind: 'ollama', label: 'Ollama', defaultModel: 'qwen2.5-coder:7b' }
  };
}

export const KEYED_PROVIDERS = ['claude', 'openai', 'gemini'];

/* ------------------------------ kho khóa ------------------------------ */

export function parseKeys(raw) {
  if (!raw) return [];
  const seen = new Set();
  const out = [];
  for (const part of String(raw).split(/[,;\r\n\s]+/)) {
    const k = part.trim();
    if (k && !seen.has(k)) {
      seen.add(k);
      out.push(k);
    }
  }
  return out;
}

function readFileKeys() {
  try {
    const obj = JSON.parse(fs.readFileSync(keysFile(), 'utf8'));
    return obj && typeof obj === 'object' ? obj : {};
  } catch {
    return {};
  }
}

export function getKeys(provider) {
  const table = providerTable()[provider];
  if (!table || !KEYED_PROVIDERS.includes(provider)) return [];
  const fileData = readFileKeys();
  const fromFile = fileData[provider] || (provider === 'claude' ? fileData.anthropic : null);
  if (Array.isArray(fromFile) && fromFile.length > 0) return fromFile.filter((k) => typeof k === 'string' && k);
  // VITE_<TÊN> là tên cũ của bản trước (khi khóa còn bị nhúng vào giao diện); vẫn đọc để không mất cấu hình cũ.
  for (const envKey of table.envKeys || []) {
    const raw = process.env[envKey] || process.env[`VITE_${envKey}`];
    const parsed = parseKeys(raw);
    if (parsed.length > 0) return parsed;
  }
  return [];
}

export function keyStatus() {
  const file = readFileKeys();
  const out = {};
  for (const p of KEYED_PROVIDERS) {
    const keys = getKeys(p);
    const fromFile = Array.isArray(file[p]) && file[p].length > 0;
    out[p] = {
      configured: keys.length > 0,
      count: keys.length,
      hints: keys.map((k) => `…${k.slice(-4)}`),
      source: keys.length === 0 ? 'none' : fromFile ? 'file' : 'env'
    };
  }
  return out;
}

export function setKeys(provider, raw) {
  if (!KEYED_PROVIDERS.includes(provider)) {
    throw new AiGatewayError(400, 'Nhà cung cấp này không dùng API key.', 'BAD_PROVIDER');
  }
  const keys = parseKeys(raw);
  if (keys.length > 20) throw new AiGatewayError(400, 'Tối đa 20 khóa mỗi nhà cung cấp.', 'BAD_KEY');
  for (const k of keys) {
    if (k.length < 8 || k.length > 300 || !/^[A-Za-z0-9._\-:~+\/=]+$/.test(k)) {
      throw new AiGatewayError(400, 'Khóa API có ký tự hoặc độ dài không hợp lệ.', 'BAD_KEY');
    }
  }
  const data = readFileKeys();
  if (keys.length === 0) delete data[provider];
  else data[provider] = keys;
  const file = keysFile();
  fs.writeFileSync(file, JSON.stringify(data, null, 2), { encoding: 'utf8', mode: 0o600 });
  try {
    fs.chmodSync(file, 0o600);
  } catch {
    // Windows: bỏ qua
  }
  // Khóa mới thì bỏ ghi nhớ "khóa này vừa lỗi" của khóa cũ
  resetGatewayState();
  return keyStatus()[provider];
}

/* ------------------------------ tiện ích gọi ------------------------------ */

function allKnownKeys() {
  return KEYED_PROVIDERS.flatMap((p) => getKeys(p));
}

/** Xóa mọi khóa đang lưu khỏi chuỗi lỗi (một số nhà cung cấp lặp lại khóa trong thông báo). */
function scrub(text) {
  let s = String(text ?? '');
  for (const k of allKnownKeys()) {
    if (k.length >= 8) s = s.split(k).join('***');
  }
  return s;
}

async function fetchWithTimeout(url, options, timeoutMs) {
  const controller = new AbortController();
  const timer = setTimeout(() => controller.abort(), timeoutMs);
  try {
    return await fetch(url, { ...options, signal: controller.signal });
  } finally {
    clearTimeout(timer);
  }
}

const cooldownUntil = new Map();
const sticky = { claude: null, gemini: null };
const usageStats = new Map(); // key: `${provider}|${model}`

function numHeader(headers, name) {
  const v = headers?.get?.(name);
  if (v === null || v === undefined || v === '') return null;
  const n = Number(v);
  return Number.isFinite(n) ? n : null;
}

function extractRateLimit(headers, kind) {
  if (!headers?.get) return null;
  const isAnthropic = kind === 'anthropic';
  const tokensLimit = numHeader(headers, isAnthropic ? 'anthropic-ratelimit-tokens-limit' : 'x-ratelimit-limit-tokens');
  const tokensRemaining = numHeader(headers, isAnthropic ? 'anthropic-ratelimit-tokens-remaining' : 'x-ratelimit-remaining-tokens');
  const requestsLimit = numHeader(headers, isAnthropic ? 'anthropic-ratelimit-requests-limit' : 'x-ratelimit-limit-requests');
  const requestsRemaining = numHeader(headers, isAnthropic ? 'anthropic-ratelimit-requests-remaining' : 'x-ratelimit-remaining-requests');
  const tokensReset = headers.get(isAnthropic ? 'anthropic-ratelimit-tokens-reset' : 'x-ratelimit-reset-tokens') || null;
  if (tokensLimit === null && tokensRemaining === null && requestsLimit === null && requestsRemaining === null) {
    return null;
  }
  const tokensPct =
    tokensLimit && tokensLimit > 0 && tokensRemaining !== null
      ? Math.max(0, Math.min(100, Number(((tokensRemaining / tokensLimit) * 100).toFixed(2))))
      : null;
  return { tokensLimit, tokensRemaining, tokensPct, requestsLimit, requestsRemaining, tokensReset, observedAt: new Date().toISOString() };
}

function recordUsage(provider, requestedModel, { inputTokens = 0, outputTokens = 0, totalTokens = 0, reportedModel = null, rateLimit = null } = {}) {
  const inTok = Math.max(0, Number(inputTokens) || 0);
  const outTok = Math.max(0, Number(outputTokens) || 0);
  const totTok = Math.max(inTok + outTok, Number(totalTokens) || 0);
  const mapKey = `${provider}|${requestedModel}`;
  const prev = usageStats.get(mapKey) || {
    provider,
    model: requestedModel,
    reportedModel: null,
    requests: 0,
    inputTokens: 0,
    outputTokens: 0,
    totalTokens: 0,
    lastRateLimit: null,
    updatedAt: null
  };
  prev.requests += 1;
  prev.inputTokens += inTok;
  prev.outputTokens += outTok;
  prev.totalTokens += totTok;
  if (reportedModel) prev.reportedModel = reportedModel;
  if (rateLimit) prev.lastRateLimit = rateLimit;
  prev.updatedAt = new Date().toISOString();
  usageStats.set(mapKey, prev);
}

function getProviderModelsUsage(provider) {
  return [...usageStats.values()]
    .filter((u) => u.provider === provider)
    .sort((a, b) => String(b.updatedAt || '').localeCompare(String(a.updatedAt || '')));
}

function isRateLimit(status, message) {
  if (status === 429 || status === 503 || status === 529) return true;
  const l = String(message).toLowerCase();
  return l.includes('quota') || l.includes('rate limit') || l.includes('resource_exhausted') || l.includes('overloaded');
}

function shortError(status, raw) {
  const l = String(raw).toLowerCase();
  if (status === 429 || l.includes('quota') || l.includes('rate limit')) return 'Hết quota/giới hạn lượt gọi (429)';
  if (status === 401 || status === 403 || l.includes('invalid api key') || l.includes('api key not valid')) {
    return 'API Key không hợp lệ hoặc đã hết hạn';
  }
  if (status === 404 || l.includes('not found') || l.includes('decommissioned')) return `Model không khả dụng (${status})`;
  const first = String(raw).split('\n')[0].trim();
  return scrub(first.length > 90 ? `${first.slice(0, 87)}...` : first);
}

function netError(err, timeoutMs) {
  if (err?.name === 'AbortError') return `Quá thời gian chờ (${Math.round(timeoutMs / 1000)}s)`;
  return scrub(err?.message || 'Lỗi kết nối mạng');
}

async function tryOpenAi(endpoint, key, model, messages, temperature, maxTokens, timeoutMs = 25000, provider = 'openai') {
  try {
    const body = { model, messages, temperature };
    if (maxTokens !== undefined) body.max_tokens = maxTokens;
    const r = await fetchWithTimeout(
      endpoint,
      { method: 'POST', headers: { 'Content-Type': 'application/json', Authorization: `Bearer ${key}` }, body: JSON.stringify(body) },
      timeoutMs
    );
    const rateLimit = extractRateLimit(r.headers, 'openai');
    if (r.ok) {
      const data = await r.json();
      const text = data.choices?.[0]?.message?.content?.trim() || '';
      if (text) {
        recordUsage(provider, model, {
          inputTokens: data.usage?.prompt_tokens,
          outputTokens: data.usage?.completion_tokens,
          totalTokens: data.usage?.total_tokens,
          reportedModel: data.model || null,
          rateLimit
        });
      }
      return text ? { ok: true, text } : { ok: false, fatalAuth: false, rateLimited: false, error: 'Phản hồi rỗng' };
    }
    if (rateLimit) recordUsage(provider, model, { rateLimit });
    const errJson = await r.json().catch(() => ({}));
    const raw = errJson?.error?.message || `HTTP ${r.status}: ${r.statusText}`;
    return { ok: false, fatalAuth: r.status === 401 || r.status === 403, rateLimited: isRateLimit(r.status, raw), error: shortError(r.status, raw) };
  } catch (err) {
    return { ok: false, fatalAuth: false, rateLimited: false, error: netError(err, timeoutMs) };
  }
}

function anthropicMessagesEndpoint(baseUrl) {
  const clean = trimUrl(baseUrl);
  if (clean.endsWith('/v1/messages') || clean.endsWith('/messages')) return clean;
  if (clean.endsWith('/v1')) return `${clean}/messages`;
  return `${clean}/v1/messages`;
}

function buildAnthropicMessages(history, prompt) {
  const raw = [
    ...history.slice(-6).map((h) => ({
      role: h.role === 'agent' || h.role === 'assistant' ? 'assistant' : 'user',
      content: String(h.content ?? '').trim()
    })),
    { role: 'user', content: String(prompt ?? '').trim() }
  ].filter((m) => m.content);

  // Anthropic yêu cầu tin đầu là user và các lượt user/assistant xen kẽ nhau.
  const merged = [];
  for (const m of raw) {
    if (merged.length === 0 && m.role !== 'user') continue;
    const prev = merged[merged.length - 1];
    if (prev && prev.role === m.role) prev.content = `${prev.content}\n\n${m.content}`;
    else merged.push({ ...m });
  }
  return merged.length > 0 ? merged : [{ role: 'user', content: String(prompt ?? '') }];
}

async function tryAnthropic(baseUrl, key, model, systemPrompt, messages, temperature, maxTokens = 4096, timeoutMs = 45000) {
  const endpoint = anthropicMessagesEndpoint(baseUrl);
  try {
    const body = {
      model,
      max_tokens: maxTokens,
      temperature: Math.min(1, Math.max(0, temperature)),
      messages
    };
    if (systemPrompt && systemPrompt.trim()) body.system = systemPrompt;
    const r = await fetchWithTimeout(
      endpoint,
      {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
          'x-api-key': key,
          'anthropic-version': '2023-06-01'
        },
        body: JSON.stringify(body)
      },
      timeoutMs
    );
    const rateLimit = extractRateLimit(r.headers, 'anthropic');
    if (r.ok) {
      const data = await r.json();
      const text = (data.content || [])
        .filter((b) => b?.type === 'text')
        .map((b) => b.text || '')
        .join('')
        .trim();
      if (text) {
        recordUsage('claude', model, {
          inputTokens: data.usage?.input_tokens,
          outputTokens: data.usage?.output_tokens,
          reportedModel: data.model || null,
          rateLimit
        });
      }
      return text ? { ok: true, text } : { ok: false, fatalAuth: false, rateLimited: false, error: 'Phản hồi rỗng' };
    }
    if (rateLimit) recordUsage('claude', model, { rateLimit });
    const errJson = await r.json().catch(() => ({}));
    const errType = String(errJson?.error?.type || '').toLowerCase();
    const raw = errJson?.error?.message || errJson?.message || `HTTP ${r.status}: ${r.statusText}`;
    const fatalAuth =
      r.status === 401 || r.status === 403 || errType === 'authentication_error' || errType === 'permission_error';
    return {
      ok: false,
      fatalAuth,
      rateLimited: isRateLimit(r.status, `${errType} ${raw}`),
      error: shortError(r.status, raw)
    };
  } catch (err) {
    return { ok: false, fatalAuth: false, rateLimited: false, error: netError(err, timeoutMs) };
  }
}

async function tryGemini(baseUrl, key, model, payload, timeoutMs) {
  const endpoint = `${baseUrl}/models/${encodeURIComponent(model)}:generateContent`;
  try {
    const toSend = model.startsWith('gemini-2.5-')
      ? { ...payload, generationConfig: { ...payload.generationConfig, thinkingConfig: { thinkingBudget: 0 } } }
      : payload;
    const r = await fetchWithTimeout(
      endpoint,
      { method: 'POST', headers: { 'Content-Type': 'application/json', 'x-goog-api-key': key }, body: JSON.stringify(toSend) },
      timeoutMs
    );
    if (r.ok) {
      const data = await r.json();
      const text = (data.candidates?.[0]?.content?.parts || []).map((p) => p.text || '').join('').trim();
      if (text) {
        recordUsage('gemini', model, {
          inputTokens: data.usageMetadata?.promptTokenCount,
          outputTokens: data.usageMetadata?.candidatesTokenCount,
          totalTokens: data.usageMetadata?.totalTokenCount
        });
      }
      return text ? { ok: true, text } : { ok: false, fatalAuth: false, rateLimited: false, error: 'Phản hồi rỗng' };
    }
    const errJson = await r.json().catch(() => ({}));
    const raw = errJson?.error?.message || `HTTP ${r.status}: ${r.statusText}`;
    const l = raw.toLowerCase();
    const fatalAuth = l.includes('api key not valid') || l.includes('api_key_invalid') || l.includes('permission denied');
    return { ok: false, fatalAuth, rateLimited: isRateLimit(r.status, raw), error: shortError(r.status, raw) };
  } catch (err) {
    return { ok: false, fatalAuth: false, rateLimited: false, error: netError(err, timeoutMs) };
  }
}

const GEMINI_WATERFALL = ['gemini-3.5-flash', 'gemini-3.5-flash-lite', 'gemini-2.5-flash', 'gemini-2.5-flash-lite', 'gemini-flash-latest'];

async function liveFlashModels(baseUrl, key) {
  try {
    const r = await fetchWithTimeout(`${baseUrl}/models`, { method: 'GET', headers: { 'x-goog-api-key': key } }, 5000);
    if (!r.ok) return [];
    const data = await r.json();
    const exclude = /(tts|image|audio|vision|embedding|aqa|robotics|computer-use|deep-research|veo|imagen|gemma)/i;
    return (data.models || [])
      .filter((m) => m.supportedGenerationMethods?.includes('generateContent'))
      .map((m) => String(m.name || '').replace(/^models\//, ''))
      .filter((n) => n.includes('flash') && !exclude.test(n));
  } catch {
    return [];
  }
}

/* ------------------------------ kiểm tra đầu vào ------------------------------ */

function cleanModel(model, fallback) {
  const m = String(model || fallback || '').trim().replace(/^models\//, '');
  if (!m) return fallback;
  if (m.length > 100 || !/^[A-Za-z0-9._:\/\-]+$/.test(m) || m.includes('..') || m.startsWith('/')) {
    throw new AiGatewayError(400, 'Tên model không hợp lệ.', 'BAD_MODEL');
  }
  return m;
}

function cleanOllamaUrl(raw) {
  const value = trimUrl(raw || process.env.OLLAMA_URL || 'http://localhost:11434');
  let u;
  try {
    u = new URL(value);
  } catch {
    throw new AiGatewayError(400, 'Địa chỉ Ollama không hợp lệ.', 'BAD_URL');
  }
  if (!['http:', 'https:'].includes(u.protocol) || u.username || u.password) {
    throw new AiGatewayError(400, 'Địa chỉ Ollama phải là http(s) và không chứa tài khoản.', 'BAD_URL');
  }
  return value;
}

function buildMessages(systemPrompt, history, prompt, mapRole) {
  return [
    ...(systemPrompt ? [{ role: 'system', content: systemPrompt }] : []),
    ...history.slice(-6).map((h) => ({ role: mapRole(h.role), content: String(h.content ?? '') })),
    { role: 'user', content: prompt }
  ];
}

function normalizeRequest(body) {
  const b = body || {};
  const provider = String(b.provider || '');
  const table = providerTable()[provider];
  if (!table) throw new AiGatewayError(400, 'Nhà cung cấp AI không hợp lệ.', 'BAD_PROVIDER');
  const history = Array.isArray(b.history) ? b.history.filter((h) => h && typeof h === 'object') : [];
  const temperature = Number.isFinite(Number(b.temperature)) ? Math.min(2, Math.max(0, Number(b.temperature))) : 0.1;
  return {
    provider,
    table,
    model: cleanModel(b.model, table.defaultModel),
    temperature,
    prompt: typeof b.prompt === 'string' ? b.prompt : '',
    systemPrompt: typeof b.systemPrompt === 'string' ? b.systemPrompt : '',
    history,
    ollamaUrl: provider === 'ollama' ? cleanOllamaUrl(b.baseUrl) : null,
    numCtx: Math.min(131072, Math.max(2048, Number(b.numCtx) || Number(process.env.OLLAMA_NUM_CTX) || 8192))
  };
}

function requireKeys(provider, label) {
  const keys = getKeys(provider);
  if (keys.length === 0) {
    throw new AiGatewayError(400, `Chưa cấu hình ${label} API Key. Nhập khóa trong Cài đặt (khóa được lưu ở máy chủ, không lưu ở trình duyệt).`, 'NO_KEY');
  }
  return keys;
}

/* ------------------------------ gọi mô hình ------------------------------ */

async function runWithKeyRotation({ provider, table, requestedModel, invoke }) {
  const keys = requireKeys(provider, table.label);
  const models = [...new Set([requestedModel, ...(table.fallbackModels || [])])];

  const st = table.sticky ? sticky[provider] : null;
  if (st && Date.now() < st.expiresAt && keys.includes(st.key)) {
    const res = await invoke(st.key, st.model);
    if (res.ok) return res.text;
    sticky[provider] = null;
  }

  const errors = [];
  let authErrors = 0;
  for (const model of models) {
    for (let i = 0; i < keys.length; i++) {
      const cd = `${provider}|${keys[i].slice(-6)}|${model}`;
      if (Date.now() < (cooldownUntil.get(cd) || 0)) continue;
      const res = await invoke(keys[i], model);
      if (res.ok) {
        if (table.sticky) sticky[provider] = { key: keys[i], model, expiresAt: Date.now() + 300000 };
        return res.text;
      }
      if (res.fatalAuth) {
        authErrors++;
        cooldownUntil.set(cd, Date.now() + 300000);
      } else {
        cooldownUntil.set(cd, Date.now() + (res.rateLimited ? 60000 : 120000));
      }
      errors.push(`Key#${i + 1}/${model}: ${res.error}`);
    }
  }
  if (authErrors === keys.length * models.length) {
    throw new AiGatewayError(401, `${table.label} API Key không hợp lệ hoặc đã hết hạn.`, 'BAD_KEY');
  }
  throw new AiGatewayError(502, `Lỗi gọi ${table.label} (${errors.slice(0, 2).join(' | ')})`, 'UPSTREAM');
}

async function chatOpenAiLike(r) {
  const { table, provider } = r;
  const endpoint = `${table.baseUrl}/chat/completions`;
  const messages = buildMessages(r.systemPrompt, r.history, r.prompt, (role) => (role === 'agent' ? 'assistant' : 'user'));
  return runWithKeyRotation({
    provider,
    table,
    requestedModel: r.model,
    invoke: (key, model) => tryOpenAi(endpoint, key, model, messages, r.temperature)
  });
}

async function chatAnthropic(r) {
  const { table, provider } = r;
  const messages = buildAnthropicMessages(r.history, r.prompt);
  return runWithKeyRotation({
    provider,
    table,
    requestedModel: r.model,
    invoke: (key, model) => tryAnthropic(table.baseUrl, key, model, r.systemPrompt, messages, r.temperature)
  });
}

async function chatGemini(r) {
  const { table } = r;
  const keys = requireKeys('gemini', table.label);
  const model = r.model.startsWith('gemini-') || r.model.startsWith('tunedModels/') ? r.model : table.defaultModel;
  const payload = {
    system_instruction: { parts: [{ text: r.systemPrompt }] },
    contents: [
      ...r.history.slice(-4).map((h) => {
        const c = String(h.content ?? '');
        return { role: h.role === 'agent' ? 'model' : 'user', parts: [{ text: c.length > 2000 ? c.slice(0, 2000) : c }] };
      }),
      { role: 'user', parts: [{ text: r.prompt }] }
    ],
    generationConfig: { temperature: r.temperature }
  };

  const st = sticky.gemini;
  if (st && Date.now() < st.expiresAt && keys.includes(st.key)) {
    const res = await tryGemini(table.baseUrl, st.key, st.model, payload, 20000);
    if (res.ok) return res.text;
    sticky.gemini = null;
  }

  const errors = [];
  let valid = keys.length;
  const primary = [...new Set([model, ...GEMINI_WATERFALL])];
  for (const m of primary) {
    for (let i = 0; i < keys.length; i++) {
      const cd = `gemini|${keys[i].slice(-6)}|${m}`;
      if (Date.now() < (cooldownUntil.get(cd) || 0)) continue;
      const res = await tryGemini(table.baseUrl, keys[i], m, payload, 20000);
      if (res.ok) {
        sticky.gemini = { key: keys[i], model: m, expiresAt: Date.now() + 300000 };
        return res.text;
      }
      if (res.fatalAuth) {
        valid--;
        cooldownUntil.set(cd, Date.now() + 300000);
      } else {
        cooldownUntil.set(cd, Date.now() + (res.rateLimited ? 180000 : 120000));
      }
      errors.push(`Key#${i + 1}/${m}: ${res.error}`);
    }
  }
  if (valid <= 0) throw new AiGatewayError(401, 'Tất cả Gemini API Key đều không hợp lệ hoặc đã hết hạn.', 'BAD_KEY');

  for (let i = 0; i < keys.length; i++) {
    const live = (await liveFlashModels(table.baseUrl, keys[i])).filter((m) => !primary.includes(m));
    for (const m of live) {
      const cd = `gemini|${keys[i].slice(-6)}|${m}`;
      if (Date.now() < (cooldownUntil.get(cd) || 0)) continue;
      const res = await tryGemini(table.baseUrl, keys[i], m, payload, 16000);
      if (res.ok) {
        sticky.gemini = { key: keys[i], model: m, expiresAt: Date.now() + 300000 };
        return res.text;
      }
      cooldownUntil.set(cd, Date.now() + 180000);
      errors.push(`Key#${i + 1}/${m}: ${res.error}`);
    }
  }
  throw new AiGatewayError(502, `Không thể nhận phản hồi từ Gemini (${errors.slice(0, 2).join(' | ')})`, 'UPSTREAM');
}

async function chatOllama(r) {
  const messages = buildMessages(r.systemPrompt, r.history, r.prompt, (role) => (role === 'agent' ? 'assistant' : 'user'));
  try {
    const resp = await fetchWithTimeout(
      `${r.ollamaUrl}/api/chat`,
      {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        // num_ctx: Ollama mặc định chỉ 2048-4096 token và âm thầm cắt phần đầu lời nhắc (lược đồ, quy tắc) khi dài hơn.
        body: JSON.stringify({ model: r.model, messages, stream: false, options: { temperature: r.temperature, num_ctx: r.numCtx } })
      },
      180000
    );
    if (!resp.ok) throw new AiGatewayError(502, `Ollama trả về HTTP ${resp.status}. Kiểm tra model "${r.model}".`, 'UPSTREAM');
    const data = await resp.json();
    const text = data.message?.content || '';
    if (!text) throw new AiGatewayError(502, 'Không có phản hồi từ Ollama.', 'UPSTREAM');
    recordUsage('ollama', r.model, {
      inputTokens: data.prompt_eval_count,
      outputTokens: data.eval_count
    });
    // prompt_eval_count chạm trần num_ctx nghĩa là lời nhắc có thể đã bị cắt
    const truncated = Number(data.prompt_eval_count) >= r.numCtx - 8;
    return { text, warning: truncated ? `Lời nhắc có thể đã bị cắt vì chạm giới hạn ngữ cảnh ${r.numCtx} token; tăng "Ngữ cảnh Ollama" trong Cài đặt.` : undefined };
  } catch (err) {
    if (err instanceof AiGatewayError) throw err;
    throw new AiGatewayError(502, `Không thể kết nối tới Ollama tại ${r.ollamaUrl}. Kiểm tra xem tiến trình ollama serve đã khởi động. (${netError(err, 180000)})`, 'UPSTREAM');
  }
}

/** Trả { text, warning? }. */
export async function aiChat(body) {
  const r = normalizeRequest(body);
  if (!r.prompt.trim()) throw new AiGatewayError(400, 'Lời nhắc trống.', 'BAD_REQUEST');
  if (r.table.kind === 'openai') return { text: await chatOpenAiLike(r) };
  if (r.table.kind === 'anthropic') return { text: await chatAnthropic(r) };
  if (r.table.kind === 'gemini') return { text: await chatGemini(r) };
  return chatOllama(r);
}

/** Trả { success, message, latencyMs }. Không bao giờ ném lỗi chứa khóa. */
export async function aiTest(body) {
  const started = Date.now();
  let r;
  try {
    r = normalizeRequest({ ...(body || {}), prompt: 'ping' });
  } catch (err) {
    return { success: false, message: err.message };
  }
  try {
    if (r.table.kind === 'ollama') {
      const resp = await fetchWithTimeout(`${r.ollamaUrl}/api/tags`, {}, 8000);
      if (!resp.ok) return { success: false, message: `Ollama HTTP ${resp.status}` };
      const data = await resp.json();
      const names = data?.models?.map((m) => m.name).join(', ') || 'Chưa có model';
      return { success: true, message: `Kết nối Ollama thành công. Các model khả dụng: ${names}`, latencyMs: Date.now() - started };
    }
    const keys = getKeys(r.provider);
    if (keys.length === 0) return { success: false, message: `Chưa có ${r.table.label} API Key trên máy chủ. Nhập khóa rồi bấm Lưu.` };
    const errors = [];
    if (r.table.kind === 'openai' || r.table.kind === 'anthropic') {
      const endpoint = r.table.kind === 'openai' ? `${r.table.baseUrl}/chat/completions` : null;
      const invokeTest = (key, model) =>
        r.table.kind === 'openai'
          ? tryOpenAi(endpoint, key, model, [{ role: 'user', content: 'ping' }], 0, 5, 10000, r.provider)
          : tryAnthropic(r.table.baseUrl, key, model, '', [{ role: 'user', content: 'ping' }], 0, 16, 15000);
      for (const model of [...new Set([r.model, ...(r.table.fallbackModels || [])])]) {
        for (let i = 0; i < keys.length; i++) {
          const res = await invokeTest(keys[i], model);
          if (res.ok) {
            const keyInfo = keys.length > 1 ? ` · Key #${i + 1}/${keys.length}` : '';
            const sw = model !== r.model ? ` (tự động chuyển dự phòng sang ${model})` : '';
            return { success: true, message: `Kết nối ${r.table.label} (${model}${keyInfo}) thành công!${sw}`, latencyMs: Date.now() - started };
          }
          errors.push(`Key#${i + 1} (${model}): ${res.error}`);
        }
      }
    } else {
      const ping = { contents: [{ role: 'user', parts: [{ text: 'ping' }] }], generationConfig: { maxOutputTokens: 5 } };
      const model = r.model.startsWith('gemini-') ? r.model : r.table.defaultModel;
      for (const m of [...new Set([model, ...GEMINI_WATERFALL])]) {
        for (let i = 0; i < keys.length; i++) {
          const res = await tryGemini(r.table.baseUrl, keys[i], m, ping, 10000);
          if (res.ok) {
            const keyInfo = keys.length > 1 ? ` · Key #${i + 1}/${keys.length}` : '';
            const sw = m !== model ? ` (tự động chuyển sang ${m} do ${model} hết quota)` : '';
            return { success: true, message: `Kết nối Gemini (${m}${keyInfo}) thành công!${sw}`, latencyMs: Date.now() - started };
          }
          errors.push(`Key#${i + 1}/${m}: ${res.error}`);
        }
      }
    }
    return { success: false, message: `Lỗi kết nối ${r.table.label} — ${errors[0] || 'Không thể kết nối'}` };
  } catch (err) {
    return { success: false, message: scrub(err?.message || 'Không thể kết nối tới dịch vụ AI') };
  }
}

/* ------------------------------ kiểm tra hạn mức & token ------------------------------ */

function safeOrigin(baseUrl) {
  try {
    return new URL(baseUrl).origin;
  } catch {
    return null;
  }
}

function safeHost(baseUrl) {
  try {
    return new URL(baseUrl).host;
  } catch {
    return null;
  }
}

const pctRemaining = (available, granted) =>
  granted > 0 ? Math.max(0, Math.min(100, Number(((available / granted) * 100).toFixed(2)))) : 0;

async function fetchJsonQuiet(url, headers, timeoutMs = 8000) {
  try {
    const r = await fetchWithTimeout(url, { method: 'GET', headers }, timeoutMs);
    if (!r.ok) return null;
    const ct = r.headers.get('content-type') || '';
    if (!ct.includes('json')) return null;
    return await r.json();
  } catch {
    return null;
  }
}

async function fetchBillingUsd(origin, headers) {
  const now = Date.now();
  const start = new Date(now - 90 * 86400000).toISOString().slice(0, 10);
  const end = new Date(now + 86400000).toISOString().slice(0, 10);
  const [sub, usage] = await Promise.all([
    fetchJsonQuiet(`${origin}/v1/dashboard/billing/subscription`, headers, 5000),
    fetchJsonQuiet(`${origin}/v1/dashboard/billing/usage?start_date=${start}&end_date=${end}`, headers, 5000)
  ]);
  const grantedUsd = Number(sub?.hard_limit_usd ?? sub?.system_hard_limit_usd);
  if (!Number.isFinite(grantedUsd) || grantedUsd <= 0) return null;
  const usedUsdRaw = Number(usage?.total_usage);
  const usedUsd = Number.isFinite(usedUsdRaw) ? Math.max(0, usedUsdRaw / 100) : null;
  const remainingUsd = usedUsd !== null ? Math.max(0, grantedUsd - usedUsd) : null;
  const expiresAt = Number(sub?.access_until) > 0 ? new Date(Number(sub.access_until) * 1000).toISOString() : null;
  return { grantedUsd, usedUsd, remainingUsd, expiresAt };
}

async function fetchKeyQuota(provider, table, key, index) {
  const hint = `…${key.slice(-4)}`;
  const base = { index: index + 1, hint, supported: false };
  if (table.kind === 'gemini') {
    return { ...base, reason: 'Google Gemini API không cung cấp endpoint tra cứu % token còn lại (xem tại Google AI Studio).' };
  }
  const origin = safeOrigin(table.baseUrl);
  if (!origin) return { ...base, reason: 'Không xác định được endpoint kiểm tra.' };
  const authHeaders = { Authorization: `Bearer ${key}` };

  // OpenRouter hỗ trợ tra cứu trực tiếp số dư theo key.
  if (table.baseUrl.includes('openrouter.ai')) {
    const data = await fetchJsonQuiet(`${trimUrl(table.baseUrl)}/auth/key`, authHeaders);
    const limit = Number(data?.data?.limit);
    const usage = Number(data?.data?.usage || 0);
    const remain = Number(data?.data?.limit_remaining);
    if (data?.data && Number.isFinite(usage)) {
      const unlimited = !Number.isFinite(limit) || limit <= 0;
      const available = unlimited ? null : Number.isFinite(remain) ? Math.max(0, remain) : Math.max(0, limit - usage);
      return {
        ...base,
        supported: true,
        unit: 'usd',
        unlimited,
        granted: unlimited ? null : limit,
        used: usage,
        remaining: available,
        remainingPct: unlimited ? 100 : pctRemaining(available, limit),
        usdGranted: unlimited ? null : limit,
        usdUsed: usage,
        usdRemaining: available,
        modelLimitsEnabled: false,
        modelLimits: [],
        expiresAt: null
      };
    }
  }

  // Relay chuẩn New API / One API (ví dụ gpt.teamsoclo.site): /api/usage/token không tốn token.
  const tokenRes = await fetchJsonQuiet(`${origin}/api/usage/token`, authHeaders);
  if (tokenRes?.code === true && tokenRes?.data) {
    const d = tokenRes.data;
    const unlimited = Boolean(d.unlimited_quota);
    const granted = Math.max(0, Number(d.total_granted) || 0);
    const used = Math.max(0, Number(d.total_used) || 0);
    const available = Math.max(0, Number(d.total_available ?? (granted - used)) || 0);
    const billing = await fetchBillingUsd(origin, authHeaders);
    const modelLimitsEnabled = Boolean(d.model_limits_enabled);
    const rawLimits = d.model_limits && typeof d.model_limits === 'object' ? d.model_limits : {};
    const modelLimits = Object.entries(rawLimits).map(([model, val]) => ({
      model,
      limit: typeof val === 'number' ? val : null,
      allowed: typeof val === 'boolean' ? val : null
    }));
    const expiresAt = Number(d.expires_at) > 0 ? new Date(Number(d.expires_at) * 1000).toISOString() : billing?.expiresAt || null;
    // Không trả d.name vì một số relay lưu mã CDK trong trường này.
    return {
      ...base,
      supported: true,
      unit: 'quota',
      unlimited,
      granted,
      used,
      remaining: available,
      remainingPct: unlimited ? 100 : pctRemaining(available, granted),
      usdGranted: billing?.grantedUsd ?? null,
      usdUsed: billing?.usedUsd ?? null,
      usdRemaining: billing?.remainingUsd ?? null,
      modelLimitsEnabled,
      modelLimits,
      expiresAt
    };
  }

  // Dự phòng: billing endpoint kiểu OpenAI cũ (nếu máy chủ có mở).
  const billing = await fetchBillingUsd(origin, authHeaders);
  if (billing && billing.usedUsd !== null) {
    return {
      ...base,
      supported: true,
      unit: 'usd',
      unlimited: false,
      granted: billing.grantedUsd,
      used: billing.usedUsd,
      remaining: billing.remainingUsd,
      remainingPct: pctRemaining(billing.remainingUsd, billing.grantedUsd),
      usdGranted: billing.grantedUsd,
      usdUsed: billing.usedUsd,
      usdRemaining: billing.remainingUsd,
      modelLimitsEnabled: false,
      modelLimits: [],
      expiresAt: billing.expiresAt
    };
  }

  const hintText =
    provider === 'claude'
      ? 'Endpoint hiện tại không mở API tra cứu số dư (key Anthropic chính chủ xem tại console.anthropic.com).'
      : 'Endpoint hiện tại không mở API tra cứu số dư (key OpenAI chính chủ xem tại platform.openai.com).';
  return { ...base, reason: hintText };
}

/** Trả hạn mức/token còn lại (không tốn token) và thống kê token theo từng model trong phiên. */
export async function getAiQuota() {
  const table = providerTable();
  const providers = {};

  for (const p of KEYED_PROVIDERS) {
    const info = table[p];
    const keys = getKeys(p);
    const keyResults =
      keys.length > 0 ? await Promise.all(keys.map((k, i) => fetchKeyQuota(p, info, k, i))) : [];
    const anySupported = keyResults.some((k) => k.supported);
    providers[p] = {
      provider: p,
      label: info.label,
      configured: keys.length > 0,
      keyCount: keys.length,
      supported: anySupported,
      unlimited: false,
      baseUrlHost: safeHost(info.baseUrl),
      reason:
        keys.length === 0
          ? 'Chưa cấu hình API Key.'
          : anySupported
            ? null
            : keyResults[0]?.reason || 'Không hỗ trợ tra cứu số dư.',
      keys: keyResults,
      models: getProviderModelsUsage(p)
    };
  }

  providers.ollama = {
    provider: 'ollama',
    label: 'Ollama (Local)',
    configured: true,
    keyCount: 0,
    supported: true,
    unlimited: true,
    baseUrlHost: 'local',
    reason: null,
    keys: [],
    models: getProviderModelsUsage('ollama')
  };

  return { checkedAt: new Date().toISOString(), providers };
}

/** Dùng cho kiểm thử: xóa bộ nhớ tạm cooldown/sticky. */
export function resetGatewayState() {
  cooldownUntil.clear();
  sticky.claude = null;
  sticky.gemini = null;
}
