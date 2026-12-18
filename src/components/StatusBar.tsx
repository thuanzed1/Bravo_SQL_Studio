import React from 'react';
import { Database, Activity, Check, ShieldCheck, Server, Layers } from 'lucide-react';
import type { RagConfig } from '../types';

interface StatusBarProps {
  lastExecution?: {
    rows: number;
    timeSec: number;
  };
  databaseName?: string;
  tableCount?: number;
  isLiveDb?: boolean;
  isSqliteFile?: boolean;
  serverName?: string;
  ragConfig?: RagConfig;
  ragOnline?: boolean;
}

export const StatusBar: React.FC<StatusBarProps> = ({ 
  lastExecution,
  databaseName = 'Bravo10R2_Demo',
  tableCount = 6,
  isLiveDb = false,
  isSqliteFile = true,
  serverName = 'localhost',
  ragConfig,
  ragOnline
}) => {
  return (
    <footer className="h-[24px] bg-[var(--bg-titlebar)] text-[var(--text-secondary)] flex items-center justify-between px-3 text-[11px] select-none font-mono shrink-0 z-40 border-t border-[var(--border-subtle)]">
      {/* Left items: Bravo IDE version & DB connection */}
      <div className="flex items-center gap-2.5">
        <span className="font-semibold text-[var(--text-primary)]">
          Bravo Studio 1.0
        </span>

        <span className="text-[var(--border-strong)]">|</span>

        <div className="flex items-center gap-1.5 font-sans font-medium text-[var(--bravo-primary)]">
          <span className={`w-1.5 h-1.5 rounded-full ${isLiveDb ? 'bg-emerald-400 animate-pulse' : 'bg-[var(--bravo-primary)]'}`} />
          <span>{isLiveDb ? 'SQL Server Live' : 'Connected'}</span>
        </div>

        <span className="text-[var(--border-strong)]">·</span>

        <div className="flex items-center gap-1 text-[var(--text-primary)] font-sans">
          {isLiveDb ? (
            <Server size={11} className="text-emerald-400" />
          ) : (
            <Database size={11} className="text-[var(--bravo-primary)]" />
          )}
          <span className="font-mono">{databaseName}</span>
          {isLiveDb && serverName && (
            <span className="text-[10px] text-emerald-400/80">[{serverName}]</span>
          )}
          <span className="text-[var(--text-muted)] text-[10px]">({tableCount} tables)</span>
        </div>

        <span className="text-[var(--border-strong)] hidden sm:inline">|</span>

        <span className="text-[var(--text-muted)] hidden sm:inline">
          {isLiveDb && !isSqliteFile ? 'T-SQL / SQL Server' : 'SQLite File DB / T-SQL Compat'}
        </span>

        {ragConfig && (
          <>
            <span className="text-[var(--border-strong)] hidden lg:inline">|</span>
            <span
              className={`hidden lg:flex items-center gap-1 text-[10px] ${ragOnline ? 'text-emerald-400' : 'text-[var(--text-muted)]'}`}
              title={ragOnline ? 'ChromaDB + FAISS Vector RAG đang hoạt động' : 'Fallback Retrieval (Chưa bật Python RAG)'}
            >
              <Layers size={10} />
              <span>
                RAG: {ragConfig.enabled ? `${ragConfig.engine.toUpperCase()} Top-${ragConfig.topK}${ragConfig.expandFk ? '+FK' : ''}` : 'Full-Schema'}
              </span>
            </span>
          </>
        )}
      </div>

      {/* Right items: Execution stats & Encoding */}
      <div className="flex items-center gap-3">
        {lastExecution && (
          <div className="flex items-center gap-1.5 text-[var(--text-primary)]">
            <Activity size={11} className="text-[var(--bravo-primary)]" />
            <span>{lastExecution.rows} dòng</span>
            <span className="text-[var(--text-muted)]">·</span>
            <span>{lastExecution.timeSec}s</span>
            <span className="text-[var(--border-strong)] ml-1">|</span>
          </div>
        )}

        <div className="hidden md:flex items-center gap-1 text-[var(--text-muted)]">
          <ShieldCheck size={11} className="text-[var(--bravo-primary)]" />
          <span>BRAVO Standard</span>
          <span className="text-[var(--border-strong)] ml-1">|</span>
        </div>

        <div className="flex items-center gap-1 text-[var(--text-secondary)]">
          <Check size={11} className="text-[var(--bravo-primary)]" />
          <span>UTF-8</span>
        </div>
      </div>
    </footer>
  );
};
