/// <reference types="vite/client" />

interface ImportMetaEnv {
  readonly VITE_API_BASE?: string
}

// Set by /config.js.
interface Window {
  APP_CONFIG?: { apiBase?: string }
}
