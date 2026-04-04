function csrfToken() {
  return document.querySelector('meta[name="csrf-token"]')?.getAttribute("content") || ""
}

export async function api(path, opts = {}) {
  const url = path.startsWith("/") ? `/api${path}` : `/api/${path}`
  const headers = {
    Accept: "application/json",
    "X-CSRF-Token": csrfToken(),
    ...opts.headers
  }
  if (opts.body && !headers["Content-Type"]) {
    headers["Content-Type"] = "application/json"
  }
  const res = await fetch(url, {
    credentials: "same-origin",
    ...opts,
    headers
  })
  const data = await res.json().catch(() => ({}))
  if (!res.ok) {
    const msg = data.error || data.message || res.statusText
    throw new Error(typeof msg === "string" ? msg : JSON.stringify(msg))
  }
  return data
}
