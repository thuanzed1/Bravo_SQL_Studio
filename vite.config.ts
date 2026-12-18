import tailwindcss from '@tailwindcss/vite';
import react from '@vitejs/plugin-react';
import { defineConfig } from 'vite';
import type { Plugin } from 'vite';

const RUNTIME_DATA_PATH_RE = /(?:^|[\\/])(rag_store|rag_service|database|server|docs)(?:[\\/]|$)|\.(db|db-wal|db-shm|sqlite3?|sqlite3?-wal|sqlite3?-shm|sql)$/i;

function ignoreRuntimeStoresPlugin(): Plugin {
  return {
    name: 'ignore-runtime-stores-hmr',
    handleHotUpdate({ file }) {
      if (RUNTIME_DATA_PATH_RE.test(file)) {
        return [];
      }
    }
  };
}

export default defineConfig({
  plugins: [react(), tailwindcss(), ignoreRuntimeStoresPlugin()],
  server: {
    port: 5173,
    open: true,
    watch: {
      ignored: [
        '**/rag_store/**',
        '**/rag_service/**',
        '**/database/**',
        '**/server/**',
        '**/docs/**',
        '**/*.db',
        '**/*.db-wal',
        '**/*.db-shm',
        '**/*.sqlite',
        '**/*.sqlite3',
        '**/*.sqlite3-wal',
        '**/*.sqlite3-shm',
        '**/*.sql'
      ]
    },
    proxy: {
      '/api': {
        target: `http://127.0.0.1:${process.env.BACKEND_PORT || 5000}`,
        changeOrigin: true
      }
    }
  }
});
