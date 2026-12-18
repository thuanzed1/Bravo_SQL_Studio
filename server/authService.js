import crypto from 'node:crypto';
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import jwt from 'jsonwebtoken';
import { findUserById, findUserByUsername, verifyPassword } from './authStore.js';

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const SECRET_FILE = path.join(__dirname, '.auth_secret');

export const AUTH_COOKIE_NAME = 'bravo_session';
const TOKEN_TTL_SECONDS = Number(process.env.AUTH_TOKEN_TTL_SECONDS || 8 * 3600);

const MAX_FAILED_ATTEMPTS = 5;
const ATTEMPT_WINDOW_MS = 5 * 60 * 1000;
const LOCKOUT_MS = 60 * 1000;
const USER_CACHE_TTL_MS = 5000;

let cachedSecret = null;
const revokedJtis = new Map(); // jti -> expMs
const loginAttempts = new Map(); // key -> { count, firstAttemptAt, lockedUntil }
const userLookupCache = new Map(); // userId -> { user, cachedAt }

function getJwtSecret() {
  if (process.env.JWT_SECRET && process.env.JWT_SECRET.trim().length >= 16) {
    return process.env.JWT_SECRET.trim();
  }
  if (cachedSecret) return cachedSecret;
  try {
    const existing = fs.readFileSync(SECRET_FILE, 'utf8').trim();
    if (existing.length >= 32) {
      cachedSecret = existing;
      return cachedSecret;
    }
  } catch {
    // Chưa có file secret -> tạo mới
  }
  cachedSecret = crypto.randomBytes(48).toString('hex');
  try {
    fs.writeFileSync(SECRET_FILE, cachedSecret, { mode: 0o600 });
  } catch {
    // Không ghi được file vẫn dùng secret trong RAM
  }
  return cachedSecret;
}

function pruneRevoked() {
  const now = Date.now();
  for (const [jti, expMs] of revokedJtis.entries()) {
    if (expMs <= now) revokedJtis.delete(jti);
  }
}

function parseCookies(cookieHeader) {
  const map = {};
  if (!cookieHeader || typeof cookieHeader !== 'string') return map;
  for (const part of cookieHeader.split(';')) {
    const idx = part.indexOf('=');
    if (idx <= 0) continue;
    const key = part.slice(0, idx).trim();
    const val = part.slice(idx + 1).trim();
    try {
      map[key] = decodeURIComponent(val);
    } catch {
      map[key] = val;
    }
  }
  return map;
}

export function extractToken(req) {
  const auth = req.headers.authorization;
  if (typeof auth === 'string' && auth.startsWith('Bearer ')) {
    const bearer = auth.slice(7).trim();
    if (bearer) return bearer;
  }
  const cookies = parseCookies(req.headers.cookie);
  return cookies[AUTH_COOKIE_NAME] || null;
}

function cookieOptions() {
  return {
    httpOnly: true,
    sameSite: 'lax',
    path: '/',
    maxAge: TOKEN_TTL_SECONDS * 1000,
    secure: process.env.COOKIE_SECURE === 'true'
  };
}

function setAuthCookie(res, token) {
  res.cookie(AUTH_COOKIE_NAME, token, cookieOptions());
}

function clearAuthCookie(res) {
  res.clearCookie(AUTH_COOKIE_NAME, {
    httpOnly: true,
    sameSite: 'lax',
    path: '/'
  });
}

function signAuthToken(user) {
  const jti = crypto.randomUUID();
  const token = jwt.sign(
    {
      sub: String(user.id),
      username: user.username,
      role: user.role,
      jti
    },
    getJwtSecret(),
    { algorithm: 'HS256', expiresIn: TOKEN_TTL_SECONDS }
  );
  return { token, jti };
}

async function getLiveUserCached(userId, bypassCache = false) {
  const now = Date.now();
  if (!bypassCache) {
    const cached = userLookupCache.get(userId);
    if (cached && now - cached.cachedAt < USER_CACHE_TTL_MS) {
      return cached.user;
    }
  }
  const user = await findUserById(userId);
  if (user) {
    userLookupCache.set(userId, { user, cachedAt: now });
  } else {
    userLookupCache.delete(userId);
  }
  return user;
}

export async function verifySessionToken(token, { bypassCache = false } = {}) {
  if (!token) return { ok: false, status: 401, code: 'UNAUTHENTICATED', message: 'Vui lòng đăng nhập để tiếp tục.' };
  let payload;
  try {
    payload = jwt.verify(token, getJwtSecret(), { algorithms: ['HS256'] });
  } catch {
    return { ok: false, status: 401, code: 'INVALID_TOKEN', message: 'Phiên đăng nhập không hợp lệ hoặc đã hết hạn.' };
  }

  pruneRevoked();
  if (!payload?.jti || revokedJtis.has(payload.jti)) {
    return { ok: false, status: 401, code: 'TOKEN_REVOKED', message: 'Phiên đăng nhập đã kết thúc. Vui lòng đăng nhập lại.' };
  }

  const user = await getLiveUserCached(Number(payload.sub), bypassCache);
  if (!user) {
    return { ok: false, status: 401, code: 'USER_NOT_FOUND', message: 'Tài khoản không còn tồn tại.' };
  }
  if (user.status !== 'active') {
    return { ok: false, status: 403, code: 'ACCOUNT_LOCKED', message: 'Tài khoản đã bị khóa. Liên hệ quản trị viên.' };
  }

  return {
    ok: true,
    user,
    jti: payload.jti,
    expMs: payload.exp ? payload.exp * 1000 : Date.now() + TOKEN_TTL_SECONDS * 1000
  };
}

function getAttemptKey(req, username) {
  const ip = req.ip || req.socket?.remoteAddress || 'local';
  return `${ip}::${String(username || '').trim().toLowerCase()}`;
}

function checkRateLimit(key) {
  const entry = loginAttempts.get(key);
  if (!entry) return null;
  const now = Date.now();
  if (entry.lockedUntil && entry.lockedUntil > now) {
    return Math.ceil((entry.lockedUntil - now) / 1000);
  }
  if (now - entry.firstAttemptAt > ATTEMPT_WINDOW_MS) {
    loginAttempts.delete(key);
  }
  return null;
}

function recordFailedAttempt(key) {
  const now = Date.now();
  const prev = loginAttempts.get(key);
  if (!prev || now - prev.firstAttemptAt > ATTEMPT_WINDOW_MS) {
    loginAttempts.set(key, { count: 1, firstAttemptAt: now, lockedUntil: 0 });
    return;
  }
  const nextCount = prev.count + 1;
  const lockedUntil = nextCount >= MAX_FAILED_ATTEMPTS ? now + LOCKOUT_MS : 0;
  loginAttempts.set(key, {
    count: nextCount,
    firstAttemptAt: prev.firstAttemptAt,
    lockedUntil
  });
}

export async function requireAuth(req, res, next) {
  try {
    const token = extractToken(req);
    const result = await verifySessionToken(token);
    if (!result.ok) {
      if (token) clearAuthCookie(res);
      return res.status(result.status).json({
        ok: false,
        status: 'error',
        code: result.code,
        errorMessage: result.message
      });
    }
    req.user = result.user;
    req.authSession = { jti: result.jti, expMs: result.expMs };
    next();
  } catch (err) {
    res.status(500).json({
      ok: false,
      status: 'error',
      code: 'AUTH_INTERNAL_ERROR',
      errorMessage: err instanceof Error ? err.message : 'Lỗi kiểm tra xác thực.'
    });
  }
}

export function requireAdmin(req, res, next) {
  requireAuth(req, res, () => {
    if (req.user?.role !== 'admin') {
      return res.status(403).json({
        ok: false,
        status: 'error',
        code: 'FORBIDDEN',
        errorMessage: 'Thao tác này yêu cầu quyền quản trị viên (admin).'
      });
    }
    next();
  });
}

export async function handleLogin(req, res) {
  const { username, password } = req.body || {};
  const cleanUsername = typeof username === 'string' ? username.trim() : '';
  const rawPassword = typeof password === 'string' ? password : '';

  if (!cleanUsername || !rawPassword) {
    return res.status(400).json({
      ok: false,
      code: 'MISSING_CREDENTIALS',
      errorMessage: 'Vui lòng nhập đầy đủ tên đăng nhập và mật khẩu.'
    });
  }

  const attemptKey = getAttemptKey(req, cleanUsername);
  const retryAfterSec = checkRateLimit(attemptKey);
  if (retryAfterSec !== null) {
    return res.status(429).json({
      ok: false,
      code: 'TOO_MANY_ATTEMPTS',
      errorMessage: `Đăng nhập sai quá nhiều lần. Vui lòng thử lại sau ${retryAfterSec} giây.`
    });
  }

  try {
    const user = await findUserByUsername(cleanUsername);
    const matched = user ? await verifyPassword(rawPassword, user.password_hash) : false;

    if (!user || !matched) {
      recordFailedAttempt(attemptKey);
      return res.status(401).json({
        ok: false,
        code: 'INVALID_CREDENTIALS',
        errorMessage: 'Tên đăng nhập hoặc mật khẩu không đúng.'
      });
    }

    if (user.status !== 'active') {
      return res.status(403).json({
        ok: false,
        code: 'ACCOUNT_LOCKED',
        errorMessage: 'Tài khoản đã bị khóa. Vui lòng liên hệ quản trị viên.'
      });
    }

    loginAttempts.delete(attemptKey);
    const { token } = signAuthToken(user);
    const safeUser = {
      id: user.id,
      username: user.username,
      role: user.role,
      status: user.status
    };
    userLookupCache.set(user.id, { user: safeUser, cachedAt: Date.now() });
    setAuthCookie(res, token);

    return res.json({
      ok: true,
      user: safeUser
    });
  } catch (err) {
    return res.status(500).json({
      ok: false,
      code: 'AUTH_ERROR',
      errorMessage: err instanceof Error ? err.message : 'Lỗi xác thực trên máy chủ.'
    });
  }
}

export async function handleLogout(req, res) {
  const token = extractToken(req);
  if (token) {
    try {
      const decoded = jwt.verify(token, getJwtSecret(), { algorithms: ['HS256'] });
      if (decoded?.jti) {
        const expMs = decoded.exp ? decoded.exp * 1000 : Date.now() + TOKEN_TTL_SECONDS * 1000;
        revokedJtis.set(decoded.jti, expMs);
      }
      if (decoded?.sub) {
        userLookupCache.delete(Number(decoded.sub));
      }
    } catch {
      // Token hết hạn hoặc không hợp lệ: vẫn xóa cookie bình thường
    }
  }
  clearAuthCookie(res);
  res.json({ ok: true });
}

export async function handleMe(req, res) {
  try {
    const token = extractToken(req);
    const result = await verifySessionToken(token, { bypassCache: true });
    if (!result.ok) {
      if (token) clearAuthCookie(res);
      return res.status(result.status).json({
        ok: false,
        authenticated: false,
        code: result.code,
        errorMessage: result.message
      });
    }
    return res.json({
      ok: true,
      authenticated: true,
      user: result.user
    });
  } catch (err) {
    return res.status(500).json({
      ok: false,
      authenticated: false,
      errorMessage: err instanceof Error ? err.message : 'Không kiểm tra được phiên đăng nhập.'
    });
  }
}
