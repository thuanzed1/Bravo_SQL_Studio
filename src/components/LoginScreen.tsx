import React, { useState } from 'react';
import { Lock, User, Eye, EyeOff, LogIn, AlertCircle, Loader2, Sun, Moon, ShieldCheck } from 'lucide-react';
import type { AuthUser } from '../types';
import { loginWithCredentials } from '../services/backendApi';

interface LoginScreenProps {
  onLoginSuccess: (user: AuthUser) => void;
  theme: 'dark' | 'light';
  onToggleTheme: () => void;
  notice?: string | null;
}

export const LoginScreen: React.FC<LoginScreenProps> = ({
  onLoginSuccess,
  theme,
  onToggleTheme,
  notice
}) => {
  const [username, setUsername] = useState('');
  const [password, setPassword] = useState('');
  const [showPassword, setShowPassword] = useState(false);
  const [submitting, setSubmitting] = useState(false);
  const [errorMessage, setErrorMessage] = useState<string | null>(null);

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    if (submitting) return;

    const cleanUser = username.trim();
    if (!cleanUser || !password) {
      setErrorMessage('Vui lòng nhập đầy đủ tên đăng nhập và mật khẩu.');
      return;
    }

    setSubmitting(true);
    setErrorMessage(null);

    try {
      const res = await loginWithCredentials(cleanUser, password);
      if (res.ok) {
        onLoginSuccess(res.user);
      } else {
        setErrorMessage(res.errorMessage);
        setPassword('');
      }
    } finally {
      setSubmitting(false);
    }
  };

  return (
    <div className="min-h-screen w-screen bg-[var(--bg-app)] text-[var(--text-primary)] flex flex-col items-center justify-center p-4 relative select-none">
      {/* Theme switcher */}
      <button
        type="button"
        onClick={onToggleTheme}
        className="absolute top-4 right-4 flex items-center gap-1.5 px-2.5 py-1.5 rounded-lg bg-[var(--bg-card)] border border-[var(--border-default)] text-xs text-[var(--text-secondary)] hover:text-[var(--text-primary)] hover:border-[var(--border-strong)] transition-colors cursor-pointer"
        title={theme === 'dark' ? 'Chuyển sang Giao diện Sáng' : 'Chuyển sang Giao diện Tối'}
      >
        {theme === 'dark' ? (
          <>
            <Sun size={14} className="text-amber-400" />
            <span>Sáng</span>
          </>
        ) : (
          <>
            <Moon size={14} className="text-indigo-600" />
            <span>Tối</span>
          </>
        )}
      </button>

      <div className="w-full max-w-[390px] rounded-2xl bg-[var(--bg-card)] border border-[var(--border-default)] shadow-xl overflow-hidden">
        {/* Header */}
        <div className="px-6 pt-6 pb-5 border-b border-[var(--border-subtle)] bg-[var(--bg-sidebar)]">
          <div className="flex items-center gap-3">
            <div className="w-9 h-9 rounded-lg bg-[var(--bravo-primary)] flex items-center justify-center text-white font-bold text-lg font-mono shadow-sm">
              B
            </div>
            <div>
              <h1 className="text-base font-semibold text-[var(--text-primary)] tracking-tight">
                Bravo SQL Studio
              </h1>
              <p className="text-xs text-[var(--text-secondary)] flex items-center gap-1 mt-0.5">
                <ShieldCheck size={12} className="text-[var(--bravo-primary)]" />
                Đăng nhập hệ thống nội bộ
              </p>
            </div>
          </div>
        </div>

        {/* Form */}
        <form onSubmit={handleSubmit} className="p-6 space-y-4">
          {notice && !errorMessage && (
            <div className="p-2.5 rounded-lg bg-amber-500/10 border border-amber-500/30 text-amber-500 text-xs flex items-start gap-2">
              <AlertCircle size={14} className="shrink-0 mt-0.5" />
              <span>{notice}</span>
            </div>
          )}

          {errorMessage && (
            <div
              role="alert"
              className="p-2.5 rounded-lg bg-rose-500/10 border border-rose-500/30 text-rose-500 text-xs flex items-start gap-2"
            >
              <AlertCircle size={14} className="shrink-0 mt-0.5" />
              <span>{errorMessage}</span>
            </div>
          )}

          <div className="space-y-1.5">
            <label htmlFor="login-username" className="block text-xs font-medium text-[var(--text-secondary)]">
              Tên đăng nhập
            </label>
            <div className="relative">
              <User size={14} className="absolute left-3 top-1/2 -translate-y-1/2 text-[var(--text-muted)]" />
              <input
                id="login-username"
                type="text"
                autoFocus
                autoComplete="username"
                placeholder="Nhập tên đăng nhập (vd: admin)"
                value={username}
                onChange={(e) => setUsername(e.target.value)}
                disabled={submitting}
                className="w-full bg-[var(--bg-input)] border border-[var(--border-default)] rounded-lg pl-9 pr-3 py-2 text-sm text-[var(--text-primary)] placeholder-[var(--text-muted)] focus:outline-none focus:border-[var(--bravo-primary)] transition-colors"
              />
            </div>
          </div>

          <div className="space-y-1.5">
            <label htmlFor="login-password" className="block text-xs font-medium text-[var(--text-secondary)]">
              Mật khẩu
            </label>
            <div className="relative">
              <Lock size={14} className="absolute left-3 top-1/2 -translate-y-1/2 text-[var(--text-muted)]" />
              <input
                id="login-password"
                type={showPassword ? 'text' : 'password'}
                autoComplete="current-password"
                placeholder="Nhập mật khẩu"
                value={password}
                onChange={(e) => setPassword(e.target.value)}
                disabled={submitting}
                className="w-full bg-[var(--bg-input)] border border-[var(--border-default)] rounded-lg pl-9 pr-9 py-2 text-sm text-[var(--text-primary)] placeholder-[var(--text-muted)] focus:outline-none focus:border-[var(--bravo-primary)] transition-colors"
              />
              <button
                type="button"
                onClick={() => setShowPassword(!showPassword)}
                tabIndex={-1}
                aria-label={showPassword ? 'Ẩn mật khẩu' : 'Hiện mật khẩu'}
                className="absolute right-2.5 top-1/2 -translate-y-1/2 text-[var(--text-muted)] hover:text-[var(--text-primary)] cursor-pointer p-0.5"
              >
                {showPassword ? <EyeOff size={15} /> : <Eye size={15} />}
              </button>
            </div>
          </div>

          <button
            type="submit"
            disabled={submitting}
            className="w-full py-2.5 px-4 rounded-lg bg-[var(--bravo-primary)] hover:bg-[var(--bravo-primary-hover)] text-white font-medium text-sm flex items-center justify-center gap-2 transition-colors cursor-pointer disabled:opacity-60 shadow-sm"
          >
            {submitting ? (
              <>
                <Loader2 size={15} className="animate-spin" />
                <span>Đang xác thực...</span>
              </>
            ) : (
              <>
                <LogIn size={15} />
                <span>Đăng nhập</span>
              </>
            )}
          </button>

          <p className="text-[11px] text-center text-[var(--text-muted)] pt-1">
            Tài khoản nội bộ được quản trị viên cấp trực tiếp trong cơ sở dữ liệu.
          </p>
        </form>
      </div>
    </div>
  );
};
