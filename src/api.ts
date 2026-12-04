import axios, { type AxiosError, type InternalAxiosRequestConfig } from 'axios'
import { useAuthStore } from './store/auth'

// index.html loads /config.js before the app. In the container nginx generates it from API_BASE at
// start, so one image serves every environment. The Vite dev server serves public/config.js, which
// sets no address, so VITE_API_BASE applies there.
const API_BASE =
  window.APP_CONFIG?.apiBase || import.meta.env.VITE_API_BASE || 'http://localhost:8000'

// Error body of the API (FastAPI HTTPException).
export type ApiError = AxiosError<{ detail?: string }>

const api = axios.create({
  baseURL: API_BASE,
})

api.interceptors.request.use((config: InternalAxiosRequestConfig) => {
  const auth = useAuthStore()
  if (auth.token) {
    config.headers.Authorization = `Bearer ${auth.token}`
  }
  return config
})

export default api