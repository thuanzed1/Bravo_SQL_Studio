import { useState, useRef, useEffect, useMemo, useCallback } from 'react';
import { FileCode, Plus, X, Loader2 } from 'lucide-react';
import { usePersistentState } from './usePersistentState';
import type {
  PanelType,
  ChatSession,
  HistoryItem,
  SavedQuery,
  AiConfig,
  TableSchema,
  TableRelationship,
  AttachedFile,
  SqlDialect,
  FileWriteMode,
  PatchAnalysisResult,
  ChatMessage,
  SyncResult,
  KnowledgeRule,
  RagConfig,
  AuthUser
} from './types';
import { ActivityBar } from './components/ActivityBar';
import { Sidebar } from './components/Sidebar';
import { TitleBar } from './components/TitleBar';
import { ConversationArea } from './components/ConversationArea';
import { CommandBar } from './components/CommandBar';
import { StatusBar } from './components/StatusBar';
import { LoginScreen } from './components/LoginScreen';
import { executeAgentQuery, generateMockResponse } from './services/sqlAgentService';
import { DEFAULT_AI_CONFIGS, dispatchConversionRequest, normalizeGeminiModel } from './services/aiClient';
import { migrateLegacyKeysToServer } from './services/keyMigration';
import { TABLES_SCHEMA, RELATIONSHIPS } from './data/quanLyKhoSchema';
import { DEFAULT_BRAVO_RULES, parseLearnInput } from './data/knowledgeBase';
import type { LearnDraft } from './data/knowledgeBase';
import { KnowledgeDialog } from './components/KnowledgeDialog';
import { PerfCompareDialog } from './components/PerfCompareDialog';
import { FilePatchPreviewModal } from './components/FilePatchPreviewModal';
import { analyzeAndModifySqlFile } from './services/fileModifier';
import { readFromDisk, writeToDisk } from './services/fileWriter';
import {
  checkBackendStatus,
  fetchLiveSchemaFromDb,
  executeSqlOnLiveDb,
  switchActiveDatabase,
  checkRagHealth,
  indexSchemaInVectorDb,
  fetchCurrentUser,
  logoutSession,
  setOnUnauthorized
} from './services/backendApi';
import type { RagHealthResponse } from './services/backendApi';

export function App() {
  const [authUser, setAuthUser] = useState<AuthUser | null>(null);
  const [authChecking, setAuthChecking] = useState<boolean>(true);
  const [authNotice, setAuthNotice] = useState<string | null>(null);

  const [activePanel, setActivePanel] = useState<PanelType>('chat');
  const [isGenerating, setIsGenerating] = useState(false);
  const inputRef = useRef<HTMLTextAreaElement>(null);

  // Dynamic Database State (Bravo10R2_Demo_SQL trên SQL Server là mặc định, hoặc CSDL người dùng nạp)
  const [databaseName, setDatabaseName] = useState<string>('Bravo10R2_Demo_SQL');
  const [tables, setTables] = useState<TableSchema[]>(TABLES_SCHEMA);
  const [relationships, setRelationships] = useState<TableRelationship[]>(RELATIONSHIPS);

  // Live SQL Server / File DB State
  const [isLiveDbConnected, setIsLiveDbConnected] = useState<boolean>(false);
  const [serverName, setServerName] = useState<string>('localhost');
  // Nguồn lược đồ đang dùng: tệp SQLite hay SQL Server thật (để hiển thị đúng tên máy chủ CSDL).
  const [isSqliteFile, setIsSqliteFile] = useState<boolean>(false);

  // Vector RAG (ChromaDB / FAISS) State
  const [ragConfig, setRagConfig] = usePersistentState<RagConfig>('bravo_rag_config_v1', {
    enabled: true,
    engine: 'chromadb',
    topK: 8,
    expandFk: true
  });
  const [ragHealth, setRagHealth] = useState<RagHealthResponse | null>(null);

  // Dynamic Open Knowledge Base State (Persisted across sessions)
  const [rules, setRules] = usePersistentState<KnowledgeRule[]>(
    'bravo_knowledge_rules',
    DEFAULT_BRAVO_RULES
  );

  const [dialogOpen, setDialogOpen] = useState(false);
  const [editingRule, setEditingRule] = useState<KnowledgeRule | null>(null);

  const handleOpenRuleDialog = (rule?: KnowledgeRule) => {
    setEditingRule(rule ?? null);
    setActivePanel('rules');
    setDialogOpen(true);
  };

  const handleSaveRule = (draft: LearnDraft, editingId?: string) => {
    if (editingId) {
      setRules(prev => prev.map(r => r.id === editingId ? { ...r, ...draft } : r));
    } else {
      setRules(prev => [
        {
          ...draft,
          id: 'rule-' + Date.now(),
          category: 'custom',
          enabled: true,
          createdAt: new Date().toLocaleDateString('vi-VN')
        },
        ...prev
      ]);
    }
    setDialogOpen(false);
    setEditingRule(null);
  };

  const handleToggleRule = (id: string) => {
    setRules(prev => prev.map(r => r.id === id ? { ...r, enabled: !r.enabled } : r));
  };

  const handleDeleteRule = (id: string) => {
    setRules(prev => prev.filter(r => r.id !== id));
  };

  const handleImportRules = (imported: KnowledgeRule[]) => {
    setRules(imported);
  };

  const handleResetRules = () => {
    if (window.confirm('Khôi phục danh sách quy tắc về bộ quy tắc chuẩn gốc của BRAVO ERP?')) {
      setRules(DEFAULT_BRAVO_RULES);
    }
  };

  useEffect(() => {
    // Tự động đồng bộ nội dung mới nhất của các quy tắc cốt lõi (core) và bổ sung quy tắc mới vào bộ quy tắc đã lưu
    setRules(prev => {
      const defaultMap = new Map(DEFAULT_BRAVO_RULES.map(def => [def.id, def]));
      let changed = false;

      const updated = prev.map(r => {
        const def = defaultMap.get(r.id);
        if (def && r.category === 'core') {
          if (
            r.title !== def.title ||
            r.description !== def.description ||
            r.ruleText !== def.ruleText ||
            r.exampleGood !== def.exampleGood ||
            r.exampleBad !== def.exampleBad
          ) {
            changed = true;
            return {
              ...def,
              enabled: r.enabled
            };
          }
        }
        return r;
      });

      const existingIds = new Set(updated.map(r => r.id));
      const missingDefaults = DEFAULT_BRAVO_RULES.filter(def => !existingIds.has(def.id));
      if (missingDefaults.length > 0) {
        changed = true;
        return [...updated, ...missingDefaults];
      }

      return changed ? updated : prev;
    });
  }, [setRules]);

  useEffect(() => {
    let alive = true;
    fetchCurrentUser().then((res) => {
      if (!alive) return;
      if (res.authenticated && res.user) {
        setAuthUser(res.user);
      } else {
        setAuthUser(null);
      }
      setAuthChecking(false);
    });
    return () => {
      alive = false;
    };
  }, []);

  useEffect(() => {
    setOnUnauthorized(() => {
      setAuthUser(null);
      setIsLiveDbConnected(false);
      setAuthNotice('Phiên đăng nhập đã hết hạn hoặc bị thu hồi. Vui lòng đăng nhập lại.');
    });
    return () => setOnUnauthorized(null);
  }, []);

  const handleLoginSuccess = useCallback((user: AuthUser) => {
    setAuthNotice(null);
    setAuthUser(user);
  }, []);

  const handleLogout = useCallback(async () => {
    await logoutSession();
    setAuthUser(null);
    setIsLiveDbConnected(false);
    setAuthNotice('Bạn đã đăng xuất khỏi hệ thống.');
  }, []);

  useEffect(() => {
    if (!authUser) return;
    let isMounted = true;
    async function initLiveDb() {
      const status = await checkBackendStatus();
      if (!isMounted) return;
      if (status.success) {
        setIsLiveDbConnected(true);
        if (status.serverName) setServerName(status.serverName);

        const [liveSchema, ragH] = await Promise.all([
          fetchLiveSchemaFromDb(false),
          checkRagHealth()
        ]);
        if (!isMounted) return;
        if (liveSchema && liveSchema.tables.length > 0) {
          setDatabaseName(liveSchema.databaseName || status.currentDb || 'Bravo10R2_Demo_SQL');
          setTables(mergeWithDataDictionary(liveSchema.tables));
          setRelationships(liveSchema.relationships);
          setIsSqliteFile(liveSchema.source === 'sqlite-file');
        } else if (status.currentDb) {
          setDatabaseName(status.currentDb);
        }
        setRagHealth(ragH);
      } else {
        const ragH = await checkRagHealth();
        if (isMounted) setRagHealth(ragH);
      }
    }
    initLiveDb();
    return () => { isMounted = false; };
  }, [authUser]);

  // Giữ nguyên Từ điển dữ liệu (Data Dictionary) chuẩn ERP khi đồng bộ số dòng thực tế từ SQL Server
  const mergeWithDataDictionary = (liveTables: TableSchema[]): TableSchema[] => {
    return liveTables.map((lt) => {
      const dictTable = TABLES_SCHEMA.find(
        (dt) => dt.name.toLowerCase() === lt.name.toLowerCase()
      );
      if (!dictTable) return lt;
      return {
        ...lt,
        fullName: dictTable.fullName || lt.fullName,
        description: dictTable.description || lt.description,
        columns: lt.columns.map((lc) => {
          const dictCol = dictTable.columns.find(
            (dc) => dc.name.toLowerCase() === lc.name.toLowerCase()
          );
          if (!dictCol) return lc;
          return {
            ...lc,
            type: dictCol.type || lc.type,
            description: dictCol.description || lc.description,
            checkConstraint: dictCol.checkConstraint || lc.checkConstraint,
            defaultValue: dictCol.defaultValue || lc.defaultValue
          };
        })
      };
    });
  };

  const handleSyncLiveSchema = async (): Promise<SyncResult> => {
    try {
      const status = await checkBackendStatus();
      if (!status.success) {
        setIsLiveDbConnected(false);
        return {
          success: false,
          message: status.message || 'Không thể kết nối đến Backend Server (port 5000). Hãy chạy "npm run dev".'
        };
      }

      setIsLiveDbConnected(true);
      if (status.serverName) setServerName(status.serverName);

      const liveSchema = await fetchLiveSchemaFromDb(true);
      if (liveSchema && liveSchema.tables.length > 0) {
        const mergedTables = mergeWithDataDictionary(liveSchema.tables);
        setTables(mergedTables);
        setRelationships(liveSchema.relationships);
          setIsSqliteFile(liveSchema.source === 'sqlite-file');
        setDatabaseName(liveSchema.databaseName);

        indexSchemaInVectorDb(liveSchema.databaseName, mergedTables, liveSchema.relationships)
          .then(() => checkRagHealth().then(setRagHealth))
          .catch(() => {});

        const totalRows = liveSchema.tables.reduce((acc, t) => acc + (t.rowCount || 0), 0);
        return {
          success: true,
          message: `Đồng bộ thành công từ ${status.serverName || 'Database Engine'}`,
          databaseName: liveSchema.databaseName,
          serverName: status.serverName || 'localhost',
          tableCount: liveSchema.tables.length,
          totalRows,
          latencyMs: status.latencyMs || 0
        };
      }

      return {
        success: false,
        message: 'Không tìm thấy bảng nào trong database ' + (status.currentDb || databaseName)
      };
    } catch (err: any) {
      return {
        success: false,
        message: err.message || 'Lỗi khi đồng bộ từ SQL Server.'
      };
    }
  };

  const handleSwitchDatabase = async (newDb: string): Promise<SyncResult> => {
    try {
      const switched = await switchActiveDatabase(newDb);
      if (!switched) {
        return {
          success: false,
          message: `Không thể chuyển sang database [${newDb}]`
        };
      }
      return await handleSyncLiveSchema();
    } catch (err: any) {
      return {
        success: false,
        message: err.message || `Lỗi khi chuyển sang CSDL [${newDb}]`
      };
    }
  };

  // Attached File State for workspace SQL file (undefined = chưa chọn, null = người dùng chủ động gỡ)
  const [attachedFile, setAttachedFile] = useState<AttachedFile | null | undefined>(undefined);

  // Theme State: 'dark' or 'light'
  const [theme, setTheme] = useState<'dark' | 'light'>(() => {
    try {
      const saved = localStorage.getItem('bravo_theme');
      if (saved === 'light' || saved === 'dark') return saved;
    } catch {}
    return 'dark';
  });

  // Apply theme class to <html> element
  useEffect(() => {
    const root = document.documentElement;
    if (theme === 'light') {
      root.classList.remove('dark');
      root.classList.add('light');
    } else {
      root.classList.remove('light');
      root.classList.add('dark');
    }
    try {
      localStorage.setItem('bravo_theme', theme);
    } catch {}
  }, [theme]);

  const handleToggleTheme = () => {
    setTheme(prev => prev === 'dark' ? 'light' : 'dark');
  };

  // Load AI configuration from localStorage or use default (với hỗ trợ tự động lấy API key cài sẵn trong code)
  const [aiConfig, setAiConfig] = useState<AiConfig>(() => {
    try {
      const saved = localStorage.getItem('bravo_sql_ai_config');
      if (saved) {
        // Khóa API không còn ở trình duyệt: bỏ trường apiKey của bản cũ khỏi bộ nhớ (migrateLegacyKeysToServer
        // chuyển khóa lên máy chủ rồi xóa khỏi localStorage).
        const { apiKey: _legacyKey, ...parsed } = JSON.parse(saved);
        if (!parsed?.provider || !(parsed.provider in DEFAULT_AI_CONFIGS)) {
          return DEFAULT_AI_CONFIGS.gemini;
        }
        const defaults = (DEFAULT_AI_CONFIGS as Record<string, AiConfig>)[parsed.provider];
        if (parsed.provider === 'gemini') parsed.model = normalizeGeminiModel(parsed.model);
        if (parsed.provider === 'ollama' && !parsed.numCtx) parsed.numCtx = defaults.numCtx;
        // Nhà cung cấp dùng địa chỉ cố định ở máy chủ: bỏ địa chỉ cũ lưu từ bản trước
        if (parsed.provider !== 'ollama') parsed.baseUrl = '';
        return parsed;
      }
    } catch {
      // fallback
    }
    return DEFAULT_AI_CONFIGS.gemini;
  });

  // Save AI config to localStorage on change
  const handleUpdateAiConfig = (newConfig: AiConfig) => {
    setAiConfig(newConfig);
    try {
      localStorage.setItem('bravo_sql_ai_config', JSON.stringify(newConfig));
    } catch {
      // ignore
    }
  };

  // Chuyển khóa API còn sót trong trình duyệt (bản cũ) lên máy chủ nội bộ rồi xóa khỏi localStorage (chỉ admin).
  useEffect(() => {
    if (authUser?.role !== 'admin') return;
    let cancelled = false;
    const attempt = async (n: number) => {
      const moved = await migrateLegacyKeysToServer();
      if (cancelled) return;
      if (moved.length > 0) console.info(`[BRAVO] Đã chuyển khóa API (${moved.join(', ')}) từ trình duyệt lên máy chủ nội bộ.`);
      else if (n < 3 && localStorage.getItem('bravo_provider_keys_v1') !== null) setTimeout(() => attempt(n + 1), 4000 * (n + 1));
    };
    attempt(0);
    return () => {
      cancelled = true;
    };
  }, [authUser]);

  // Persistent state in localStorage
  const rawCoderSqlDemo = `/optimize SELECT o.itemid,
    (SELECT vt.name FROM dbo.b20item vt WHERE vt.id = o.itemid) AS Ten_vt,
    o.quantity AS Ton_Dau_SL,
    nhap.SL_Nhap,
    xuat.SL_Xuat
FROM dbo.b30openinventory o
LEFT JOIN (
    SELECT d.itemid, SUM(d.quantity) AS SL_Nhap
    FROM dbo.b30accdocpurchase1 d
    WHERE d.isactive = 1 AND d.warehouseid = (SELECT id FROM dbo.b20warehouse WHERE code = 'K01')
        AND d.docdate >= '2025-01-01' AND d.docdate < '2025-02-01'
    GROUP BY d.itemid
) nhap ON o.itemid = nhap.itemid
LEFT JOIN (
    SELECT d.itemid, SUM(d.quantity) AS SL_Xuat
    FROM dbo.b30accdocsales1 d
    WHERE d.isactive = 1 AND d.warehouseid = (SELECT id FROM dbo.b20warehouse WHERE code = 'K01')
        AND d.docdate >= '2025-01-01' AND d.docdate < '2025-02-01'
    GROUP BY d.itemid
) xuat ON o.itemid = xuat.itemid
WHERE o.fiscalyear = 2025 AND o.period = 1 AND o.warehouseid = (SELECT id FROM dbo.b20warehouse WHERE code = 'K01')`;

  const defaultSessions: ChatSession[] = [
    {
      id: 'session-1',
      title: 'Luồng 1 · Sinh Tồn kho K01',
      createdAt: 'Hôm nay, 10:15',
      lastActive: 'Vừa xong',
      messages: [
        {
          id: 'msg-user-1',
          role: 'user',
          timestamp: '10:15',
          content: '/tonkho tháng 1/2025 cho Kho tổng Hà Nội (K01)',
          commandType: '/tonkho'
        },
        { ...generateMockResponse('/tonkho tháng 1/2025 cho Kho tổng Hà Nội (K01)'), id: 'msg-agent-1' }
      ]
    },
    {
      id: 'session-2',
      title: 'Luồng 2 · Tối ưu SQL thô (Coder)',
      createdAt: 'Hôm nay, 10:20',
      lastActive: 'Vừa xong',
      messages: [
        {
          id: 'msg-user-opt-1',
          role: 'user',
          timestamp: '10:20',
          content: rawCoderSqlDemo,
          commandType: '/optimize'
        },
        { ...generateMockResponse(rawCoderSqlDemo), id: 'msg-agent-opt-1' }
      ]
    },
    {
      id: 'session-3',
      title: 'Luồng 1 · Top khách hàng (2025)',
      createdAt: 'Hôm qua, 16:30',
      lastActive: 'Hôm qua',
      messages: [
        {
          id: 'msg-user-3',
          role: 'user',
          timestamp: '16:30',
          content: '/query Top 5 khách hàng mua nhiều hàng nhất theo tổng tiền xuất kho năm 2025',
          commandType: '/query'
        },
        { ...generateMockResponse('/query Top 5 khách hàng mua nhiều hàng nhất năm 2025'), id: 'msg-agent-3' }
      ]
    }
  ];

  const [sessions, setSessions] = usePersistentState<ChatSession[]>('bravo_sessions', defaultSessions);

  useEffect(() => {
    // Nâng cấp 1 lần nếu localStorage còn giữ phiên mẫu cũ (nơi /tonkho tự gọi /optimize chính nó)
    setSessions(prev => {
      const hasLegacySelfOptimize = prev.some(
        s => s.id === 'session-1' && s.messages.some(m => m.id === 'msg-user-2')
      );
      if (!hasLegacySelfOptimize) return prev;
      const customUserSessions = prev.filter(s => s.id !== 'session-1' && s.id !== 'session-2');
      return [...defaultSessions, ...customUserSessions];
    });
  // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);

  const [currentSessionId, setCurrentSessionId] = usePersistentState<string>(
    'bravo_current_session_id',
    'session-1'
  );

  // Lịch sử chỉ ghi những lần chạy thật; không có dòng mẫu dựng sẵn. Khóa mới để bỏ hai dòng mẫu của bản cũ trong localStorage.
  const [history, setHistory] = usePersistentState<HistoryItem[]>('bravo_query_history_v2', []);

  const [savedQueries, setSavedQueries] = usePersistentState<SavedQuery[]>('bravo_saved_queries', [
    {
      id: 'saved-1',
      title: 'Bảng cân đối Nhập - Xuất - Tồn Kho K01 (T1/2025)',
      sql: `SELECT u.itemid, SUM(u.Dau) AS Ton_Dau, SUM(u.Nhap) AS Nhap, SUM(u.Xuat) AS Xuat FROM (SELECT itemid, quantity AS Dau, 0 AS Nhap, 0 AS Xuat FROM dbo.b30openinventory WHERE fiscalyear = N'2025' AND period = 1 AND warehouseid = (SELECT id FROM dbo.b20warehouse WHERE code = 'K01') UNION ALL SELECT itemid, 0, quantity, 0 FROM dbo.b30accdocpurchase1 WHERE isactive = 1 AND warehouseid = (SELECT id FROM dbo.b20warehouse WHERE code = 'K01') AND docdate >= '2025-01-01' AND docdate < '2025-02-01' UNION ALL SELECT itemid, 0, 0, quantity FROM dbo.b30accdocsales1 WHERE isactive = 1 AND warehouseid = (SELECT id FROM dbo.b20warehouse WHERE code = 'K01') AND docdate >= '2025-01-01' AND docdate < '2025-02-01') u GROUP BY u.itemid;`,
      createdAt: '01/11/2026'
    },
    {
      id: 'saved-2',
      title: 'Danh sách phiếu nhập mua vật tư còn hiệu lực (isactive = 1)',
      sql: `SELECT docno, docdate, customerid, description FROM dbo.b30accdocpurchase WHERE isactive = 1 ORDER BY docdate DESC;`,
      createdAt: '01/11/2026'
    }
  ]);

  const [lastExecution, setLastExecution] = useState<{ rows: number; timeSec: number }>({
    rows: 15,
    timeSec: 0.048
  });

  const currentSession = sessions.find(s => s.id === currentSessionId) || sessions[0];

  // Tự động duy trì và kế thừa tệp đính kèm cho phiên chat hiện tại:
  // Nếu người dùng chủ động bấm 'X' gỡ tệp (attachedFile === null hoặc currentSession.attachedFile === null) -> KHÔNG hiển thị lại!
  const effectiveAttachedFile = useMemo<AttachedFile | null>(() => {
    // 1. Nếu người dùng vừa bấm X gỡ tệp trong phiên này -> lập tức ẩn
    if (attachedFile === null) {
      return null;
    }
    // 2. Nếu người dùng vừa đính kèm tệp mới -> sử dụng tệp đó
    if (attachedFile) {
      return attachedFile;
    }
    // 3. Nếu phiên này trước đó đã được đánh dấu gỡ tệp (null) -> giữ nguyên không hiển thị
    if (currentSession?.attachedFile === null) {
      return null;
    }
    // 4. Nếu phiên này có tệp đính kèm hợp lệ -> sử dụng tệp của phiên
    if (currentSession?.attachedFile) {
      return currentSession.attachedFile;
    }
    // 5. Chỉ với phiên cũ chưa từng có trường attachedFile (undefined) -> kế thừa từ tin nhắn gần nhất
    if (currentSession?.attachedFile === undefined && currentSession?.messages) {
      for (let i = currentSession.messages.length - 1; i >= 0; i--) {
        const m = currentSession.messages[i];
        if (m.attachedFile) return m.attachedFile;
      }
    }
    return null;
  }, [attachedFile, currentSession]);

  const handleAttachFile = (file: AttachedFile | null) => {
    setAttachedFile(file);
    setSessions(prev => prev.map(s => {
      if (s.id === currentSessionId) {
        return {
          ...s,
          attachedFile: file // strictly null if user clicked X, or AttachedFile if attached
        };
      }
      return s;
    }));
  };

  const handleSelectSession = (id: string) => {
    setCurrentSessionId(id);
    const target = sessions.find(s => s.id === id);
    if (target?.attachedFile !== undefined) {
      setAttachedFile(target.attachedFile);
    } else {
      const lastMsgWithFile = target?.messages.slice().reverse().find(m => m.attachedFile);
      setAttachedFile(lastMsgWithFile?.attachedFile || null);
    }
  };

  // Keyboard shortcut listener (chỉ kích hoạt sau khi đăng nhập)
  useEffect(() => {
    if (!authUser) return;
    const handleKeyDown = (e: KeyboardEvent) => {
      // Ctrl+K -> Focus Command Bar
      if (e.ctrlKey && (e.key === 'k' || e.key === 'K')) {
        e.preventDefault();
        inputRef.current?.focus();
        return;
      }

      // Ctrl+1 to Ctrl+4 -> Toggle Sidebar Panels
      if (e.ctrlKey && e.key === '1') {
        e.preventDefault();
        setActivePanel(prev => prev === 'chat' ? null : 'chat');
      } else if (e.ctrlKey && e.key === '2') {
        e.preventDefault();
        setActivePanel(prev => prev === 'history' ? null : 'history');
      } else if (e.ctrlKey && e.key === '3') {
        e.preventDefault();
        setActivePanel(prev => prev === 'saved' ? null : 'saved');
      } else if (e.ctrlKey && e.key === '4') {
        e.preventDefault();
        setActivePanel(prev => prev === 'schema' ? null : 'schema');
      } else if (e.ctrlKey && e.key === '5') {
        e.preventDefault();
        setActivePanel(prev => prev === 'rules' ? null : 'rules');
      }
    };

    window.addEventListener('keydown', handleKeyDown);
    return () => window.removeEventListener('keydown', handleKeyDown);
  }, [authUser]);

  // State & Handler for Smart File Diff Preview Modal
  const [patchPreview, setPatchPreview] = useState<{
    sql: string;
    mode: FileWriteMode;
    fileName: string;
    fileSize?: number;
    originalContent: string;
    fileHandle?: any;
    targetRoutineName?: string;
    onSuccess?: () => void;
  } | null>(null);

  const [fileNotice, setFileNotice] = useState<{ kind: 'ok' | 'error'; message: string } | null>(null);
  const undoStack = useRef<{ name: string; handle: any; before: string; after: string }[]>([]);
  const [undoCount, setUndoCount] = useState(0);
  const [perfCompare, setPerfCompare] = useState<{ before: string; after: string } | null>(null);

  const handleRequestPreviewPatch = async (
    sql: string,
    mode: FileWriteMode = 'smart-patch',
    onSuccess?: () => void,
    targetFile?: { name: string; content?: string; sizeBytes?: number; handle?: any } | null,
    targetRoutineName?: string
  ) => {
    const picked = (targetFile && targetFile.content) ? targetFile : effectiveAttachedFile;
    if (!picked) return;
    // Luôn xem trước trên nội dung mới nhất: tin nhắn cũ chỉ giữ bản chụp lúc gửi, ghi theo bản đó sẽ mất các lần chèn sau.
    const file = effectiveAttachedFile && effectiveAttachedFile.name === picked.name ? effectiveAttachedFile : picked;
    const handle = file.handle || picked.handle;
    const onDisk = await readFromDisk(handle);

    setPatchPreview({
      sql,
      mode,
      fileName: file.name,
      fileSize: file.sizeBytes,
      originalContent: onDisk ?? file.content ?? '',
      fileHandle: handle,
      targetRoutineName,
      onSuccess
    });
  };
  // Trước khi ghi đè file thật, tải về bản sao nguyên trạng (.bak) để khôi phục khi cần.
  const downloadBackup = (fileName: string, originalContent: string) => {
    if (!originalContent) return;
    const blob = new Blob([originalContent], { type: 'text/plain;charset=utf-8' });
    const url = URL.createObjectURL(blob);
    const a = document.createElement('a');
    a.href = url;
    a.download = `${fileName || 'query.sql'}.bak`;
    document.body.appendChild(a);
    a.click();
    document.body.removeChild(a);
    URL.revokeObjectURL(url);
  };

  // Đồng bộ nội dung mới vào bộ nhớ và phiên làm việc.
  const rememberFile = (name: string, content: string, handle: any) => {
    const updated: AttachedFile = { name, content, sizeBytes: new Blob([content]).size, handle };
    setAttachedFile(updated);
    setSessions(prev => prev.map(s => (s.id === currentSessionId ? { ...s, attachedFile: updated } : s)));
  };

  const downloadFile = (fileName: string, content: string) => {
    const url = URL.createObjectURL(new Blob([content], { type: 'text/plain;charset=utf-8' }));
    const a = document.createElement('a');
    a.href = url;
    a.download = fileName || 'query.sql';
    document.body.appendChild(a);
    a.click();
    document.body.removeChild(a);
    URL.revokeObjectURL(url);
  };

  // Đường ghi duy nhất: kiểm tra file trên đĩa, sao lưu, ghi, đọc lại và ghi nhận để hoàn tác.
  const applyFileChange = async (name: string, handle: any, before: string, patched: string): Promise<boolean> => {
    // Giữ đúng kiểu xuống dòng của file gốc: đoạn mô hình sinh ra dùng LF, chèn vào file CRLF sẽ bị lẫn hai kiểu.
    const after = before.includes('\r\n') ? patched.replace(/\r?\n/g, '\r\n') : patched;
    if (handle && typeof handle.createWritable === 'function') {
      const onDisk = await readFromDisk(handle);
      if (onDisk !== null && onDisk !== before) {
        rememberFile(name, onDisk, handle);
        setFileNotice({ kind: 'error', message: `Chưa ghi: ${name} đã được sửa ở nơi khác. Đã nạp nội dung mới, hãy xem trước lại.` });
        return false;
      }
      downloadBackup(name, before);
      try {
        await writeToDisk(handle, after);
      } catch (err: any) {
        setFileNotice({ kind: 'error', message: `Không ghi được ${name}: ${err?.message || err}` });
        return false;
      }
      setFileNotice({ kind: 'ok', message: `Đã ghi vào ${name}.` });
    } else {
      // Trình duyệt không cấp quyền ghi trực tiếp: tải file đã chèn về máy.
      downloadFile(name, after);
      setFileNotice({ kind: 'ok', message: `Đã tải về bản ${name} đã chèn (file gốc không bị sửa).` });
    }
    undoStack.current.push({ name, handle, before, after });
    setUndoCount(undoStack.current.length);
    rememberFile(name, after, handle);
    return true;
  };

  const handleUndoFileChange = async () => {
    const last = undoStack.current[undoStack.current.length - 1];
    if (!last) return;
    const { name, handle, before, after } = last;
    if (handle && typeof handle.createWritable === 'function') {
      const onDisk = await readFromDisk(handle);
      if (onDisk !== null && onDisk !== after &&
          !window.confirm(`${name} đã được sửa sau lần chèn này. Hoàn tác sẽ ghi đè cả những sửa đổi đó. Tiếp tục?`)) {
        return;
      }
      try {
        await writeToDisk(handle, before);
      } catch (err: any) {
        setFileNotice({ kind: 'error', message: `Không hoàn tác được ${name}: ${err?.message || err}` });
        return;
      }
    } else {
      downloadFile(name, before);
    }
    undoStack.current.pop();
    setUndoCount(undoStack.current.length);
    rememberFile(name, before, handle);
    setFileNotice({ kind: 'ok', message: `Đã hoàn tác: ${name} trở về nội dung trước khi chèn.` });
  };

  const handleConfirmPatchSave = async (_mode: FileWriteMode, updatedContent: string) => {
    if (!patchPreview) return;
    const handle = patchPreview.fileHandle ||
      (effectiveAttachedFile?.name === patchPreview.fileName ? effectiveAttachedFile.handle : undefined);
    const saved = await applyFileChange(patchPreview.fileName, handle, patchPreview.originalContent, updatedContent);
    if (saved) patchPreview.onSuccess?.();
  };

  // Smart File Save / Patch / Append implementation
  const handleSaveToFile = async (
    newSql: string,
    mode: FileWriteMode = 'smart-patch',
    fileHandle?: any,
    targetRoutineName?: string
  ): Promise<{ success: boolean; analysis: PatchAnalysisResult }> => {
    const handle = fileHandle || effectiveAttachedFile?.handle;
    const onDisk = await readFromDisk(handle);
    const before = onDisk ?? effectiveAttachedFile?.content ?? '';
    const name = handle?.name || effectiveAttachedFile?.name || 'query.sql';
    const analysis = analyzeAndModifySqlFile(before, newSql, mode, targetRoutineName);
    const success = await applyFileChange(name, handle, before, analysis.updatedContent);
    return { success, analysis };
  };
  // Direct File Overwrite implementation (legacy compatibility)
  const handleOverwriteFile = async (newSql: string, fileHandle?: any): Promise<boolean> => {
    const res = await handleSaveToFile(newSql, 'replace-all', fileHandle);
    return res.success;
  };

  const handleImportDatabase = (parsed: { databaseName: string; tables: TableSchema[]; relationships: TableRelationship[] }) => {
    setDatabaseName(parsed.databaseName);
    setTables(parsed.tables);
    setRelationships(parsed.relationships);
    indexSchemaInVectorDb(parsed.databaseName, parsed.tables, parsed.relationships)
      .then(() => checkRagHealth().then(setRagHealth))
      .catch(() => {});
  };

  const handleSendMessage = async (text: string, currentFile?: AttachedFile) => {
    if (isGenerating) return;

    const fileToUse = currentFile || attachedFile || effectiveAttachedFile || undefined;

    if (/^\/learn\b/i.test(text.trim()) && !parseLearnInput(text.trim(), fileToUse)) {
      handleOpenRuleDialog();
      return;
    }

    const timeStr = new Date().toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' });
    const userMsg = {
      id: 'user-' + Date.now(),
      role: 'user' as const,
      timestamp: timeStr,
      content: text,
      attachedFile: fileToUse
    };

    // Thêm tin nhắn người dùng và lưu đồng bộ tệp đính kèm vào cấp phiên
    setSessions(prev => prev.map(s => {
      if (s.id === currentSessionId) {
        return {
          ...s,
          lastActive: 'Vừa xong',
          attachedFile: fileToUse || s.attachedFile,
          messages: [...s.messages, userMsg]
        };
      }
      return s;
    }));

    const learnMatch = text.trim().match(/^\/learn\b/i);
    if (learnMatch) {
      const draft = parseLearnInput(text.trim(), fileToUse);
      if (draft) {
        const newRule: KnowledgeRule = {
          id: 'rule-learned-' + Date.now(),
          title: draft.title,
          ruleText: draft.ruleText,
          exampleGood: draft.exampleGood,
          category: 'learned',
          enabled: true,
          createdAt: new Date().toLocaleDateString('vi-VN')
        };
        setRules(prev => [newRule, ...prev]);
        if (!text.includes('```') && (currentFile || attachedFile)) setAttachedFile(null);

        const exampleNote = newRule.exampleGood
          ? `\n- **Code mẫu**: ${newRule.exampleGood.split('\n').length} dòng`
          : '';
        const botMsg: ChatMessage = {
          id: 'msg-' + Date.now(),
          role: 'agent',
          timestamp: timeStr,
          content: `### Đã nạp tri thức mới\n\n- **Tên quy tắc**: \`${newRule.title}\`\n- **Nội dung**: ${newRule.ruleText}${exampleNote}\n- **Phân loại**: AI tự học\n- **Trạng thái**: đang kích hoạt\n\nQuy tắc được lưu bền vững và áp dụng cho mọi phiên làm việc sau. Xem hoặc chỉnh sửa tại tab **Kho Tri Thức (Ctrl+5)**.`,
          commandType: '/learn',
          providerUsed: aiConfig.provider,
          attachedFile: fileToUse
        };

        setSessions(prev => prev.map(s =>
          s.id === currentSessionId
            ? { ...s, lastActive: 'Vừa xong', messages: [...s.messages, botMsg] }
            : s
        ));
        return;
      }
    }
    setIsGenerating(true);

    try {
      // Build conversation history for AI context (including generated SQL blocks)
      const chatHistory = currentSession.messages.map(m => ({
        role: m.role,
        content: m.sql ? `${m.content}\n\n\`\`\`sql\n${m.sql}\n\`\`\`` : m.content
      }));

      // Execute through multi-provider AI dispatcher with Vector RAG + dynamic schema + rules
      const agentMsg = await executeAgentQuery(
        text,
        aiConfig,
        chatHistory,
        tables,
        relationships,
        databaseName,
        fileToUse,
        rules,
        ragConfig
      );

      // Đảm bảo mọi tin nhắn phản hồi của agent đều kế thừa file đính kèm để hiển thị nút Lưu vào file
      if (!agentMsg.attachedFile && fileToUse) {
        agentMsg.attachedFile = fileToUse;
      }

      if (isLiveDbConnected && agentMsg.sql) {
        // Chế độ 'auto': chỉ lệnh đọc (hoặc ghi bảng tạm) được tự chạy. Lệnh thay đổi dữ liệu/cấu trúc
        // do AI sinh ra phải đợi người dùng bấm Chạy và xác nhận.
        const liveResult = await executeSqlOnLiveDb(agentMsg.sql, databaseName, 'auto');
        if (liveResult.needsConfirmation) {
          agentMsg.result = undefined;
          agentMsg.content += `\n\n> **Chưa tự chạy.** Câu lệnh này làm thay đổi dữ liệu hoặc cấu trúc (${(liveResult.reasons || []).join('; ')}). Bấm **Chạy** để chạy thử rồi hoàn tác hoặc xác nhận chạy thật.`;
        } else {
          // Kết quả thật hoặc lỗi thật từ cơ sở dữ liệu; không bao giờ thay bằng số liệu dựng sẵn.
          agentMsg.result = liveResult;
        }
      }

      // Add agent response
      setSessions(prev => prev.map(s => {
        if (s.id === currentSessionId) {
          return {
            ...s,
            lastActive: 'Vừa xong',
            messages: [...s.messages, agentMsg]
          };
        }
        return s;
      }));

      if (agentMsg.result && !agentMsg.result.sample) {
        setLastExecution({
          rows: agentMsg.result.rowCount,
          timeSec: agentMsg.result.executionTimeSec
        });

        if (agentMsg.sql) {
          setHistory(prev => [
            {
              id: 'hist-' + Date.now(),
              sql: agentMsg.sql!,
              timestamp: timeStr,
              status: agentMsg.result!.status,
              rowCount: agentMsg.result!.rowCount,
              executionTimeSec: agentMsg.result!.executionTimeSec
            },
            ...prev.slice(0, 20)
          ]);
        }
      }
    } finally {
      setIsGenerating(false);
    }
  };

  const handleConvertSql = async (sql: string, targetDialect: SqlDialect) => {
    if (isGenerating) return;

    const timeStr = new Date().toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' });
    const targetLabel = targetDialect === 'postgresql' ? 'PostgreSQL' : 'T-SQL';
    const direction = targetDialect === 'postgresql' ? 'tsql-to-pg' : 'pg-to-tsql';

    const fileToUse = effectiveAttachedFile || undefined;
    const userMsg = {
      id: 'user-' + Date.now(),
      role: 'user' as const,
      timestamp: timeStr,
      content: `Chuyển đổi câu lệnh SQL này sang cú pháp ${targetLabel} (giữ nguyên logic nghiệp vụ):`,
      attachedFile: fileToUse
    };

    setSessions(prev => prev.map(s => {
      if (s.id === currentSessionId) {
        return {
          ...s,
          lastActive: 'Vừa xong',
          attachedFile: fileToUse || s.attachedFile,
          messages: [...s.messages, userMsg]
        };
      }
      return s;
    }));

    setIsGenerating(true);

    try {
      if (aiConfig.provider === 'mock') {
        const mockMsg = generateMockResponse('/convert ' + sql);
        if (!mockMsg.attachedFile && fileToUse) {
          mockMsg.attachedFile = fileToUse;
        }
        setSessions(prev => prev.map(s => {
          if (s.id === currentSessionId) {
            return {
              ...s,
              lastActive: 'Vừa xong',
              messages: [...s.messages, mockMsg]
            };
          }
          return s;
        }));
        return;
      }

      const convRes = await dispatchConversionRequest(aiConfig, sql, direction);

      const agentMsg = {
        id: 'agent-' + Date.now(),
        role: 'agent' as const,
        timestamp: timeStr,
        content: convRes.fullText,
        commandType: '/convert',
        ragChunkCount: 3,
        reasoningSteps: convRes.reasoningSteps,
        sql: convRes.convertedSql,
        sqlTitle: `${targetLabel} — Chuyển đổi bởi ${convRes.providerLabel}`,
        sqlDialect: convRes.targetDialect,
        providerUsed: convRes.providerLabel,
        attachedFile: fileToUse,
        tips: `Mẹo: Bấm nút chuyển đổi trên khối SQL để chuyển ngược lại sang ${targetDialect === 'postgresql' ? 'T-SQL' : 'PostgreSQL'}.`
      };

      setSessions(prev => prev.map(s => {
        if (s.id === currentSessionId) {
          return {
            ...s,
            lastActive: 'Vừa xong',
            messages: [...s.messages, agentMsg]
          };
        }
        return s;
      }));
    } catch (err: any) {
      const fallbackMsg = generateMockResponse('/convert ' + sql);
      setSessions(prev => prev.map(s => {
        if (s.id === currentSessionId) {
          return {
            ...s,
            lastActive: 'Vừa xong',
            messages: [
              ...s.messages,
              {
                ...fallbackMsg,
                id: 'agent-' + Date.now(),
                content: `[Lỗi gọi ${aiConfig.provider.toUpperCase()}]: ${err.message || 'Không thể gọi AI'}\n\nDưới đây là kết quả mẫu từ Offline Knowledge Base:`
              }
            ]
          };
        }
        return s;
      }));
    } finally {
      setIsGenerating(false);
    }
  };

  const handleCreateSession = () => {
    const newId = 'session-' + Date.now();
    const newSession: ChatSession = {
      id: newId,
      title: 'Phiên mới ' + (sessions.length + 1),
      createdAt: 'Hôm nay',
      lastActive: 'Vừa tạo',
      messages: []
    };
    setSessions(prev => [newSession, ...prev]);
    setCurrentSessionId(newId);
    setAttachedFile(null);
    inputRef.current?.focus();
  };

  const handleDeleteSession = (id: string) => {
    if (sessions.length <= 1) return;
    const remaining = sessions.filter(s => s.id !== id);
    setSessions(remaining);
    if (currentSessionId === id) {
      setCurrentSessionId(remaining[0].id);
    }
  };

  const handleRunSql = async (sql: string) => {
    if (isLiveDbConnected) {
      let result = await executeSqlOnLiveDb(sql, databaseName, 'auto');
      if (result.needsConfirmation) {
        const why = (result.reasons || []).join('; ');
        if (authUser?.role !== 'admin') {
          const dryOnly = window.confirm(
            `Câu lệnh này làm thay đổi dữ liệu hoặc cấu trúc trên [${databaseName}]:\n${why}\n\n` +
            'Tài khoản của bạn (user) chỉ được phép CHẠY THỬ rồi hoàn tác (dry-run).\n' +
            'Bấm OK để chạy thử (không lưu thay đổi), hoặc Hủy.'
          );
          if (!dryOnly) return;
          result = await executeSqlOnLiveDb(sql, databaseName, 'dry-run');
        } else {
          const dry = window.confirm(
            `Câu lệnh này làm thay đổi dữ liệu hoặc cấu trúc trên [${databaseName}]:\n${why}\n\n` +
            'OK: chạy thử trong giao dịch rồi HOÀN TÁC (không lưu gì).\nHủy: xem lựa chọn chạy thật.'
          );
          if (dry) {
            result = await executeSqlOnLiveDb(sql, databaseName, 'dry-run');
          } else {
            const really = window.confirm(
              `Thực thi THẬT và LƯU thay đổi vào [${databaseName}]?\n\n${why}\n\nHành động này có thể không hoàn tác được.`
            );
            if (!really) return;
            result = await executeSqlOnLiveDb(sql, databaseName, 'commit');
          }
        }
      }
      setLastExecution({
        rows: result.rowCount,
        timeSec: result.executionTimeSec
      });

      const timeStr = new Date().toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' });
      const execMsg: ChatMessage = {
        id: 'msg-exec-' + Date.now(),
        role: 'agent',
        timestamp: timeStr,
        content: result.status === 'success'
          ? (result.dryRun
            ? `Đã **chạy thử và hoàn tác** trên **[${databaseName}]**, dữ liệu không đổi (${result.rowCount} dòng, ${result.executionTimeSec}s):`
            : `Đã thực thi trực tiếp trên SQL Server **[${databaseName}]** (${result.rowCount} dòng, ${result.executionTimeSec}s):`)
          : `Lỗi khi thực thi trên SQL Server:`,
        sql,
        sqlTitle: `Kết quả thực thi SQL Server [${databaseName}]`,
        result
      };

      setSessions(prev => prev.map(s => {
        if (s.id === currentSessionId) {
          return {
            ...s,
            lastActive: 'Vừa xong',
            messages: [...s.messages, execMsg]
          };
        }
        return s;
      }));

      setHistory(prev => [
        {
          id: 'hist-' + Date.now(),
          sql,
          timestamp: timeStr,
          status: result.status,
          rowCount: result.rowCount,
          executionTimeSec: result.executionTimeSec
        },
        ...prev.slice(0, 20)
      ]);
    } else {
      handleSendMessage('/query ' + sql);
    }
  };

  const handleSaveQuery = (title: string, sql: string) => {
    setSavedQueries(prev => [
      {
        id: 'saved-' + Date.now(),
        title,
        sql,
        createdAt: 'Vừa lưu'
      },
      ...prev
    ]);
  };

  const handleInsertPrompt = (text: string) => {
    if (inputRef.current) {
      inputRef.current.value = text;
      inputRef.current.dispatchEvent(new Event('input', { bubbles: true }));
      inputRef.current.focus();
    }
  };

  if (authChecking) {
    return (
      <div className="h-screen w-screen bg-[var(--bg-app)] text-[var(--text-secondary)] flex flex-col items-center justify-center gap-3 text-sm select-none">
        <Loader2 size={24} className="animate-spin text-[var(--bravo-primary)]" />
        <span>Đang kiểm tra phiên đăng nhập...</span>
      </div>
    );
  }

  if (!authUser) {
    return (
      <LoginScreen
        onLoginSuccess={handleLoginSuccess}
        theme={theme}
        onToggleTheme={handleToggleTheme}
        notice={authNotice}
      />
    );
  }

  return (
    <div className="flex flex-col h-screen w-screen overflow-hidden bg-[var(--bg-app)] text-[var(--text-primary)] font-sans antialiased">
      {/* Top Title Bar */}
      <TitleBar 
        aiConfig={aiConfig}
        databaseName={databaseName}
        tableCount={tables.length}
        theme={theme}
        onToggleTheme={handleToggleTheme}
        onOpenSettings={() => setActivePanel('settings')}
        onFocusCommandBar={() => inputRef.current?.focus()}
        onNewSession={handleCreateSession}
        onOpenSchema={() => setActivePanel('schema')}
        currentUser={authUser}
        onLogout={handleLogout}
      />

      {/* Center Layout: ActivityBar + Sidebar + Main Conversation */}
      <div className="flex flex-1 min-h-0 overflow-hidden">
        {/* Activity Bar */}
        <ActivityBar
          activePanel={activePanel}
          onTogglePanel={(panel) => setActivePanel(panel)}
          onOpenPerfCompare={() => setPerfCompare({ before: '', after: '' })}
        />

        {/* Collapsible Sidebar Panel with Dynamic Schema & DDL Import & Knowledge Base */}
        <Sidebar
          activePanel={activePanel}
          sessions={sessions}
          currentSessionId={currentSessionId}
          history={history}
          savedQueries={savedQueries}
          aiConfig={aiConfig}
          tables={tables}
          relationships={relationships}
          databaseName={databaseName}
          rules={rules}
          onImportDatabase={handleImportDatabase}
          onUpdateAiConfig={handleUpdateAiConfig}
          onSelectSession={handleSelectSession}
          onCreateSession={handleCreateSession}
          onDeleteSession={handleDeleteSession}
          onRunQuery={handleRunSql}
          onInsertPrompt={handleInsertPrompt}
          onSyncLiveDb={handleSyncLiveSchema}
          onSwitchDatabase={handleSwitchDatabase}
          onOpenRuleDialog={handleOpenRuleDialog}
          onToggleRule={handleToggleRule}
          onDeleteRule={handleDeleteRule}
          onImportRules={handleImportRules}
          onResetRules={handleResetRules}
          isLiveDb={isLiveDbConnected}
          isSqliteFile={isSqliteFile}
          ragConfig={ragConfig}
          onUpdateRagConfig={setRagConfig}
          ragHealth={ragHealth}
          onRefreshRagHealth={() => checkRagHealth().then(setRagHealth)}
          currentUser={authUser}
        />

        {/* Main Center Area: Bravo IDE Tab Bar + Conversation Stream + Unified Command Bar */}
        <div className="flex-1 flex flex-col min-w-0 h-full bg-[var(--bg-workspace)]">
          {/* Smart IDE Session Tab Bar (Bravo Studio style) */}
          <div className="h-[34px] bg-[var(--bg-sidebar)] border-b border-[var(--border-subtle)] flex items-center px-1.5 gap-1 overflow-x-auto shrink-0 select-none">
            {sessions.map((s) => {
              const isActive = s.id === currentSessionId;
              return (
                <div
                  key={s.id}
                  onClick={() => handleSelectSession(s.id)}
                  className={`group relative h-[28px] px-2.5 rounded-t-md flex items-center gap-1.5 text-xs cursor-pointer transition-all shrink-0 max-w-[240px] border-t-2 ${
                    isActive
                      ? 'bg-[var(--bg-workspace)] text-[var(--text-primary)] font-medium border-t-[var(--bravo-primary)] shadow-2xs'
                      : 'bg-transparent text-[var(--text-secondary)] hover:bg-[var(--bg-elevated)] hover:text-[var(--text-primary)] border-t-transparent'
                  }`}
                >
                  <FileCode
                    size={12}
                    className={isActive ? 'text-[var(--bravo-primary)] shrink-0' : 'text-[var(--text-muted)] shrink-0'}
                  />
                  <span className="truncate">{s.title}.sql</span>
                  {sessions.length > 1 && (
                    <button
                      onClick={(e) => {
                        e.stopPropagation();
                        handleDeleteSession(s.id);
                      }}
                      className="opacity-0 group-hover:opacity-100 hover:text-rose-500 p-0.5 rounded transition-opacity cursor-pointer"
                      title="Đóng tab"
                    >
                      <X size={11} />
                    </button>
                  )}
                </div>
              );
            })}

            <button
              onClick={handleCreateSession}
              className="w-6 h-6 rounded flex items-center justify-center text-[var(--text-muted)] hover:text-[var(--text-primary)] hover:bg-[var(--bg-elevated)] transition-colors shrink-0 cursor-pointer ml-0.5"
              title="Mở tab phiên mới"
            >
              <Plus size={13} />
            </button>
          </div>

          <ConversationArea
            messages={currentSession.messages}
            databaseName={databaseName}
            isGenerating={isGenerating}
            onSelectPrompt={(p) => handleSendMessage(p)}
            onRunSql={handleRunSql}
            onSaveQuery={handleSaveQuery}
            onSaveToFile={handleSaveToFile}
            onOverwriteFile={handleOverwriteFile}
            onConvertSql={handleConvertSql}
            activeFileHandle={effectiveAttachedFile?.handle}
            activeFileName={effectiveAttachedFile?.name}
            onRequestPreviewPatch={handleRequestPreviewPatch}
            onComparePerf={(before, after) => setPerfCompare({ before, after })}
          />

          {/* Unified Slash Command Frame with File Attachment */}
          <CommandBar
            inputRef={inputRef}
            attachedFile={effectiveAttachedFile}
            onAttachFile={handleAttachFile}
            onSendMessage={handleSendMessage}
          />
        </div>
      </div>

      {/* Bottom Status Bar */}
      <StatusBar
        lastExecution={lastExecution}
        databaseName={databaseName}
        tableCount={tables.length}
        isLiveDb={isLiveDbConnected}
          isSqliteFile={isSqliteFile}
        serverName={serverName}
        ragConfig={ragConfig}
        ragOnline={ragHealth?.ok}
      />

      {fileNotice && (
        <div
          role="status"
          style={{
            position: 'fixed', right: 16, bottom: 44, zIndex: 1000, maxWidth: 440,
            display: 'flex', alignItems: 'center', gap: 10, padding: '10px 14px', borderRadius: 8, fontSize: 13,
            background: 'var(--bg-card, #222733)', color: 'var(--text-primary, #eceff4)',
            border: `1px solid ${fileNotice.kind === 'error' ? '#e5484d' : 'var(--bravo-primary, #30a46c)'}`,
            boxShadow: '0 6px 20px rgba(0,0,0,.22)'
          }}
        >
          <span>{fileNotice.message}</span>
          {undoCount > 0 && (
            <button
              type="button"
              onClick={handleUndoFileChange}
              style={{
                fontWeight: 600,
                textDecoration: 'underline',
                whiteSpace: 'nowrap',
                color: 'var(--bravo-primary, #107c41)',
                cursor: 'pointer'
              }}
            >
              Hoàn tác{undoCount > 1 ? ` (${undoCount})` : ''}
            </button>
          )}
          <button
            type="button"
            aria-label="Đóng thông báo"
            onClick={() => setFileNotice(null)}
            style={{ color: 'var(--text-secondary, #9aa5b8)', cursor: 'pointer' }}
          >
            ✕
          </button>
        </div>
      )}

      {dialogOpen && (
        <KnowledgeDialog
          key={editingRule?.id ?? 'new'}
          rule={editingRule}
          onClose={() => {
            setDialogOpen(false);
            setEditingRule(null);
          }}
          onSave={handleSaveRule}
        />
      )}

      {perfCompare && (
        <PerfCompareDialog
          initialBefore={perfCompare.before}
          initialAfter={perfCompare.after}
          currentDatabase={databaseName}
          onClose={() => setPerfCompare(null)}
        />
      )}

      {patchPreview && (
        <FilePatchPreviewModal
          key={`${patchPreview.fileName}-${patchPreview.mode}-${patchPreview.targetRoutineName || ''}`}
          isOpen={Boolean(patchPreview)}
          fileName={patchPreview.fileName}
          fileSize={patchPreview.fileSize}
          originalContent={patchPreview.originalContent}
          newSql={patchPreview.sql}
          initialMode={patchPreview.mode}
          targetRoutineName={patchPreview.targetRoutineName}
          onClose={() => setPatchPreview(null)}
          onConfirmSave={handleConfirmPatchSave}
        />
      )}
    </div>
  );
}

export default App;
