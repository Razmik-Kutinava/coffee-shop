export function initTelegram() {
  if (typeof window === "undefined") return null
  const tg = window.Telegram?.WebApp
  if (!tg) return null
  try {
    tg.ready()
    tg.expand()
  } catch {
    /* ignore */
  }
  return tg
}
