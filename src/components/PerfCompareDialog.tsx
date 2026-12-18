import React, { useEffect, useMemo, useState } from 'react';
import { X, Gauge, Loader2, AlertTriangle, CheckCircle2, Download, Play, Info } from 'lucide-react';
import type { PerfCompareResult, PerfSide } from '../types';
import { comparePerformance, listMeasurableDatabases } from '../services/backendApi';

interface PerfCompareDialogProps {
  initialBefore?: string;
  initialAfter?: string;
  /** CSDL đang kết nối; nếu là SQL Server thì chọn sẵn. */
  currentDatabase?: string;
  onClose: () => void;
}

const RUN_OPTIONS = [3, 5, 11, 21];
const DEFAULT_SQL_SERVER_DB = 'Bravo10R2_Demo_SQL';

const fmt = (n: number | null | undefined, digits = 0) =>
  n === null || n === undefined ? '–' : n.toLocaleString('vi-VN', { maximumFractionDigits: digits, minimumFractionDigits: 0 });

function pctLabel(p: number | null): { text: string; tone: 'good' | 'bad' | 'flat' } {
  if (p === null) return { text: '–', tone: 'flat' };
  if (Math.abs(p) < 0.05) return { text: '0%', tone: 'flat' };
  return { text: `${p > 0 ? '+' : '−'}${Math.abs(p).toLocaleString('vi-VN', { maximumFractionDigits: 1 })}%`, tone: p < 0 ? 'good' : 'bad' };
}

const TONE_CLASS = {
  good: 'text-emerald-500 bg-emerald-500/10 border-emerald-500/30',
  bad: 'text-rose-500 bg-rose-500/10 border-rose-500/30',
  flat: 'text-[var(--text-secondary)] bg-[var(--bg-elevated)] border-[var(--border-default)]'
};

const METRICS: { key: 'reads' | 'cpuMs' | 'elapsedMs'; label: string; unit: string; hint: string }[] = [
  { key: 'reads', label: 'Số trang đọc logic (logical reads)', unit: 'trang', hint: 'Chỉ số chính: ít phụ thuộc máy, phản ánh lượng dữ liệu phải đọc.' },
  { key: 'cpuMs', label: 'Thời gian CPU', unit: 'ms', hint: 'Trung vị. Giá trị nhỏ (vài ms) dao động mạnh giữa các lần chạy.' },
  { key: 'elapsedMs', label: 'Thời gian chạy (elapsed)', unit: 'ms', hint: 'Trung vị, bộ nhớ đệm nóng.' }
];

function downloadPlan(side: PerfSide, name: string) {
  const blob = new Blob([side.planXml], { type: 'application/xml;charset=utf-8' });
  const url = URL.createObjectURL(blob);
  const a = document.createElement('a');
  a.href = url;
  a.download = `${name}.sqlplan`;
  document.body.appendChild(a);
  a.click();
  document.body.removeChild(a);
  URL.revokeObjectURL(url);
}

const PlanSummary: React.FC<{ title: string; side: PerfSide; fileName: string }> = ({ title, side, fileName }) => {
  const plan = side.plan;
  return (
    <div className="border border-[var(--border-subtle)] rounded-lg bg-[var(--bg-card)] p-3 text-[11px] space-y-2 min-w-0">
      <div className="flex items-center justify-between gap-2">
        <span className="font-semibold text-[var(--text-primary)] text-xs">{title}</span>
        {side.planXml && (
          <button
            onClick={() => downloadPlan(side, fileName)}
            className="h-6 px-2 rounded border border-[var(--border-default)] hover:bg-[var(--bg-elevated)] text-[var(--text-secondary)] flex items-center gap-1 cursor-pointer"
            title="Tải kế hoạch thực thi thật để mở bằng SQL Server Management Studio"
          >
            <Download size={11} /> .sqlplan
          </button>
        )}
      </div>
      {!plan ? (
        <div className="text-[var(--text-muted)]">Không lấy được kế hoạch thực thi.</div>
      ) : (
        <>
          <div className="text-[var(--text-secondary)]">
            {plan.operators} toán tử · chi phí ước lượng {fmt(plan.estimatedCost, 3)} · {plan.scans.length} phép quét · {plan.seeks.length} phép tìm theo chỉ mục
          </div>
          {plan.scans.length > 0 && (
            <div>
              <div className="font-medium text-amber-500 mb-0.5">Quét toàn bộ (scan)</div>
              {plan.scans.map((s, i) => (
                <div key={i} className="font-mono text-[10px] text-[var(--text-primary)] truncate" title={`${s.op} trên ${s.table}`}>
                  {s.op} · {s.table}{s.index ? ` (${s.index})` : ''} · {fmt(s.rows)} dòng
                </div>
              ))}
            </div>
          )}
          {plan.seeks.length > 0 && (
            <div>
              <div className="font-medium text-emerald-500 mb-0.5">Tìm theo chỉ mục (seek)</div>
              {plan.seeks.map((s, i) => (
                <div key={i} className="font-mono text-[10px] text-[var(--text-primary)] truncate" title={`${s.op} trên ${s.table}`}>
                  {s.table}{s.index ? ` (${s.index})` : ''} · {fmt(s.rows)} dòng
                </div>
              ))}
            </div>
          )}
          {plan.warnings.length > 0 && (
            <div className="space-y-1">
              {plan.warnings.map((w, i) => (
                <div key={i} className="flex items-start gap-1.5 text-amber-500">
                  <AlertTriangle size={11} className="shrink-0 mt-0.5" />
                  <span>
                    {w.message}
                    {w.expression && <span className="font-mono text-[10px] text-[var(--text-muted)] block break-all">{w.expression}</span>}
                  </span>
                </div>
              ))}
            </div>
          )}
          {plan.missingIndexes.length > 0 && (
            <div className="space-y-1">
              {plan.missingIndexes.map((m, i) => (
                <div key={i} className="flex items-start gap-1.5 text-sky-500">
                  <Info size={11} className="shrink-0 mt-0.5" />
                  <span>
                    Gợi ý thêm chỉ mục trên <strong>{m.table}</strong>
                    {m.impact !== null && ` (giảm khoảng ${fmt(m.impact, 0)}% chi phí)`}:
                    <span className="font-mono text-[10px] block text-[var(--text-secondary)]">
                      {[m.equality.length ? `bằng: ${m.equality.join(', ')}` : '', m.inequality.length ? `khoảng: ${m.inequality.join(', ')}` : '', m.include.length ? `kèm: ${m.include.join(', ')}` : '']
                        .filter(Boolean)
                        .join(' · ')}
                    </span>
                  </span>
                </div>
              ))}
            </div>
          )}
          {plan.scans.length === 0 && plan.warnings.length === 0 && plan.missingIndexes.length === 0 && (
            <div className="text-emerald-500 flex items-center gap-1"><CheckCircle2 size={11} /> Không có phép quét toàn bộ, cảnh báo hay gợi ý chỉ mục.</div>
          )}
        </>
      )}
    </div>
  );
};

export const PerfCompareDialog: React.FC<PerfCompareDialogProps> = ({ initialBefore = '', initialAfter = '', currentDatabase, onClose }) => {
  const [beforeSql, setBeforeSql] = useState(initialBefore);
  const [afterSql, setAfterSql] = useState(initialAfter);
  const [databases, setDatabases] = useState<string[]>([]);
  const [database, setDatabase] = useState('');
  const [runs, setRuns] = useState(5);
  const [running, setRunning] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const [result, setResult] = useState<PerfCompareResult | null>(null);
  const [reloadKey, setReloadKey] = useState(0);

  useEffect(() => {
    let alive = true;
    listMeasurableDatabases().then((list) => {
      if (!alive) return;
      setDatabases(list);
      setDatabase(
        list.find((d) => d === currentDatabase) ||
          list.find((d) => d === DEFAULT_SQL_SERVER_DB) ||
          list[0] ||
          ''
      );
    });
    return () => {
      alive = false;
    };
  }, [currentDatabase, reloadKey]);

  useEffect(() => {
    const onKey = (e: KeyboardEvent) => {
      if (e.key === 'Escape' && !running) onClose();
    };
    document.addEventListener('keydown', onKey);
    return () => document.removeEventListener('keydown', onKey);
  }, [onClose, running]);

  const canRun = !running && beforeSql.trim() !== '' && afterSql.trim() !== '' && database !== '';

  const handleRun = async () => {
    setRunning(true);
    setError(null);
    setResult(null);
    const res = await comparePerformance({ beforeSql, afterSql, database, runs });
    setRunning(false);
    if (res.ok) setResult(res.result);
    else setError(res.errorMessage);
  };

  const maxReads = useMemo(() => (result ? Math.max(result.before.reads, result.after.reads, 1) : 1), [result]);

  return (
    <div className="fixed inset-0 z-[100] flex items-center justify-center bg-black/55 backdrop-blur-sm p-4" role="dialog" aria-modal="true" aria-label="So sánh hiệu năng">
      <div className="w-full max-w-6xl max-h-[92vh] flex flex-col bg-[var(--bg-workspace)] border border-[var(--border-default)] rounded-2xl shadow-2xl overflow-hidden">
        <div className="h-11 px-4 flex items-center justify-between border-b border-[var(--border-subtle)] bg-[var(--bg-sidebar)] shrink-0">
          <div className="flex items-center gap-2 text-sm font-semibold text-[var(--text-primary)]">
            <Gauge size={16} className="text-[var(--bravo-primary)]" />
            So sánh hiệu năng: câu gốc và câu đã tối ưu
          </div>
          <button onClick={onClose} disabled={running} className="p-1 rounded hover:bg-[var(--bg-elevated)] text-[var(--text-secondary)] cursor-pointer disabled:opacity-40" aria-label="Đóng">
            <X size={16} />
          </button>
        </div>

        <div className="overflow-y-auto p-4 space-y-4">
          <div className="grid md:grid-cols-2 gap-3">
            {([['Câu gốc', beforeSql, setBeforeSql], ['Câu đã tối ưu', afterSql, setAfterSql]] as const).map(([label, value, setter]) => (
              <label key={label} className="flex flex-col gap-1 text-xs font-medium text-[var(--text-secondary)]">
                {label}
                <textarea
                  value={value}
                  onChange={(e) => setter(e.target.value)}
                  spellCheck={false}
                  rows={9}
                  placeholder={`Dán ${label.toLowerCase()} (chỉ lệnh đọc: SELECT, WITH...)`}
                  className="w-full resize-y font-mono text-xs leading-relaxed p-2.5 rounded-lg bg-[var(--bg-code)] border border-[var(--border-default)] text-[var(--text-primary)] focus:outline-none focus:border-[var(--bravo-primary)]"
                />
              </label>
            ))}
          </div>

          <div className="flex flex-wrap items-end gap-3">
            <label className="flex flex-col gap-1 text-xs font-medium text-[var(--text-secondary)]">
              CSDL SQL Server
              <select
                value={database}
                onChange={(e) => setDatabase(e.target.value)}
                className="h-8 px-2 rounded-md bg-[var(--bg-card)] border border-[var(--border-default)] text-[var(--text-primary)] text-xs min-w-[200px]"
              >
                {databases.length === 0 && <option value="">Chưa có danh sách (SQL Server chưa chạy?)</option>}
                {databases.map((d) => (
                  <option key={d} value={d}>{d}</option>
                ))}
              </select>
            </label>
            {databases.length === 0 && (
              <button
                onClick={() => setReloadKey((k) => k + 1)}
                className="h-8 px-2.5 rounded-md border border-[var(--border-default)] text-xs text-[var(--text-secondary)] hover:bg-[var(--bg-elevated)] cursor-pointer"
              >
                Tải lại
              </button>
            )}
            <label className="flex flex-col gap-1 text-xs font-medium text-[var(--text-secondary)]">
              Số lượt đo
              <select
                value={runs}
                onChange={(e) => setRuns(Number(e.target.value))}
                className="h-8 px-2 rounded-md bg-[var(--bg-card)] border border-[var(--border-default)] text-[var(--text-primary)] text-xs"
              >
                {RUN_OPTIONS.map((r) => (
                  <option key={r} value={r}>{r} lượt{r === 5 ? ' (mặc định)' : ''}</option>
                ))}
              </select>
            </label>
            <button
              onClick={handleRun}
              disabled={!canRun}
              className="h-8 px-4 rounded-md text-xs font-semibold bg-[var(--bravo-primary)] text-white hover:opacity-90 disabled:opacity-40 disabled:cursor-not-allowed flex items-center gap-1.5 cursor-pointer"
            >
              {running ? <Loader2 size={13} className="animate-spin" /> : <Play size={12} fill="currentColor" />}
              {running ? 'Đang đo...' : 'Đo và so sánh'}
            </button>
            <p className="text-[11px] text-[var(--text-muted)] flex-1 min-w-[240px] leading-snug">
              Chỉ chạy lệnh đọc, mỗi lượt nằm trong giao dịch luôn hoàn tác nên không đổi dữ liệu. Hai câu chạy xen kẽ, bỏ lượt làm nóng, lấy trung vị.
            </p>
          </div>

          {error && (
            <div className="flex items-start gap-2 p-3 rounded-lg border border-rose-500/30 bg-rose-500/10 text-rose-500 text-xs">
              <AlertTriangle size={14} className="shrink-0 mt-0.5" />
              <span>{error}</span>
            </div>
          )}

          {result && (
            <div className="space-y-4">
              {result.sameResult === true && (
                <div className="flex items-center gap-2 p-3 rounded-lg border border-emerald-500/30 bg-emerald-500/10 text-emerald-500 text-xs font-medium">
                  <CheckCircle2 size={14} /> Hai câu cho cùng tập kết quả ({fmt(result.before.rowCount)} dòng, không phân biệt thứ tự): so sánh có giá trị.
                </div>
              )}
              {result.sameResult === false && (
                <div className="flex items-center gap-2 p-3 rounded-lg border border-rose-500/40 bg-rose-500/10 text-rose-500 text-xs font-semibold">
                  <AlertTriangle size={14} /> Kết quả của hai câu KHÁC NHAU ({fmt(result.before.rowCount)} so với {fmt(result.after.rowCount)} dòng). Nhanh hơn mà sai thì không tính là tối ưu.
                </div>
              )}
              {result.sameResult === null && (
                <div className="flex items-center gap-2 p-3 rounded-lg border border-amber-500/40 bg-amber-500/10 text-amber-500 text-xs font-medium">
                  <AlertTriangle size={14} /> Chưa đối chiếu được kết quả của hai câu (quá lớn).
                </div>
              )}

              <div className="border border-[var(--border-subtle)] rounded-lg overflow-hidden bg-[var(--bg-card)]">
                <table className="w-full text-xs">
                  <thead>
                    <tr className="bg-[var(--bg-code-header)] text-[var(--text-secondary)] text-left">
                      <th className="px-3 py-2 font-medium">Chỉ số</th>
                      <th className="px-3 py-2 font-medium text-right w-28">Câu gốc</th>
                      <th className="px-3 py-2 font-medium text-right w-28">Câu tối ưu</th>
                      <th className="px-3 py-2 font-medium text-right w-24">Thay đổi</th>
                    </tr>
                  </thead>
                  <tbody>
                    {METRICS.map((m) => {
                      const p = pctLabel(result.change[m.key]);
                      return (
                        <tr key={m.key} className="border-t border-[var(--border-subtle)] align-top">
                          <td className="px-3 py-2">
                            <div className="font-medium text-[var(--text-primary)]">{m.label}</div>
                            <div className="text-[10px] text-[var(--text-muted)]">{m.hint}</div>
                            {m.key === 'reads' && (
                              <div className="mt-1.5 space-y-1" role="img" aria-label={`Số trang đọc: câu gốc ${fmt(result.before.reads)}, câu tối ưu ${fmt(result.after.reads)}`}>
                                <div className="h-2 rounded-full bg-[var(--text-muted)]/70" style={{ width: `${(result.before.reads / maxReads) * 100}%`, minWidth: 2 }} />
                                <div className="h-2 rounded-full bg-[var(--bravo-primary)]" style={{ width: `${(result.after.reads / maxReads) * 100}%`, minWidth: 2 }} />
                                <div className="text-[10px] text-[var(--text-muted)]">Thanh xám: câu gốc · thanh xanh: câu tối ưu</div>
                              </div>
                            )}
                          </td>
                          <td className="px-3 py-2 text-right font-mono text-[var(--text-primary)]">{fmt(result.before[m.key], m.key === 'reads' ? 0 : 1)} <span className="text-[10px] text-[var(--text-muted)]">{m.unit}</span></td>
                          <td className="px-3 py-2 text-right font-mono text-[var(--text-primary)]">{fmt(result.after[m.key], m.key === 'reads' ? 0 : 1)} <span className="text-[10px] text-[var(--text-muted)]">{m.unit}</span></td>
                          <td className="px-3 py-2 text-right">
                            <span className={`inline-block px-1.5 py-0.5 rounded border font-mono ${TONE_CLASS[p.tone]}`}>{p.text}</span>
                          </td>
                        </tr>
                      );
                    })}
                    <tr className="border-t border-[var(--border-subtle)]">
                      <td className="px-3 py-2 text-[var(--text-primary)] font-medium">Số dòng kết quả</td>
                      <td className="px-3 py-2 text-right font-mono text-[var(--text-primary)]">{fmt(result.before.rowCount)}</td>
                      <td className="px-3 py-2 text-right font-mono text-[var(--text-primary)]">{fmt(result.after.rowCount)}</td>
                      <td />
                    </tr>
                  </tbody>
                </table>
              </div>

              {Object.keys(result.before.byTable).length + Object.keys(result.after.byTable).length > 0 && (
                <details className="text-xs">
                  <summary className="cursor-pointer text-[var(--text-secondary)] font-medium">Số trang đọc theo từng bảng</summary>
                  <table className="mt-2 w-full max-w-xl text-[11px]">
                    <thead>
                      <tr className="text-left text-[var(--text-muted)]">
                        <th className="py-1 font-medium">Bảng</th>
                        <th className="py-1 font-medium text-right">Câu gốc</th>
                        <th className="py-1 font-medium text-right">Câu tối ưu</th>
                      </tr>
                    </thead>
                    <tbody>
                      {Array.from(new Set([...Object.keys(result.before.byTable), ...Object.keys(result.after.byTable)]))
                        .filter((t) => (result.before.byTable[t]?.reads ?? 0) + (result.after.byTable[t]?.reads ?? 0) > 0)
                        .sort((a, b) => (result.before.byTable[b]?.reads ?? 0) - (result.before.byTable[a]?.reads ?? 0))
                        .map((t) => (
                          <tr key={t} className="border-t border-[var(--border-subtle)]">
                            <td className="py-1 font-mono text-[var(--text-primary)] truncate max-w-[240px]">{t.replace(/_{3,}.*$/, '')}</td>
                            <td className="py-1 text-right font-mono">{fmt(result.before.byTable[t]?.reads ?? 0)}</td>
                            <td className="py-1 text-right font-mono">{fmt(result.after.byTable[t]?.reads ?? 0)}</td>
                          </tr>
                        ))}
                    </tbody>
                  </table>
                </details>
              )}

              <div className="grid md:grid-cols-2 gap-3">
                <PlanSummary title="Kế hoạch thực thi: câu gốc" side={result.before} fileName="cau_goc" />
                <PlanSummary title="Kế hoạch thực thi: câu tối ưu" side={result.after} fileName="cau_toi_uu" />
              </div>

              {result.notes.map((n, i) => (
                <div key={i} className="flex items-start gap-2 text-[11px] text-amber-500">
                  <AlertTriangle size={12} className="shrink-0 mt-0.5" /> {n}
                </div>
              ))}
              <p className="text-[10px] text-[var(--text-muted)] leading-snug">
                {result.method} Số trang đọc của kế hoạch song song có thể lệch dưới 1% giữa các lần đo; thời gian phụ thuộc cấu hình máy nên chỉ dùng để so sánh hai câu trong cùng một lần đo.
              </p>
            </div>
          )}
        </div>
      </div>
    </div>
  );
};
