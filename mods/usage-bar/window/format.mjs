export function until(time, now) {
    const min = Math.ceil((time - now) / 60000)
    if (!(min > 0)) return "now"
    const d = Math.floor(min / 1440), h = Math.floor((min % 1440) / 60), m = min % 60
    return d > 0 ? `${d}d ${h}h` : h > 0 ? `${h}h ${m}m` : `${m}m`
}

export function ran(startedAt, now) {
    const sec = Math.max(0, Math.floor((now - startedAt) / 1000))
    return sec < 60 ? `${sec}s` : sec < 3600 ? `${Math.floor(sec / 60)}m` : `${Math.floor(sec / 3600)}h ${Math.floor((sec % 3600) / 60)}m`
}

export function tokens(n) {
    return n >= 1000000 ? `${Math.round(n / 100000) / 10}M` : n >= 1000 ? `${Math.round(n / 1000)}k` : `${n}`
}

export function limitName(kind) {
    return { five_hour: "5 hours", seven_day: "7 days" }[kind] ?? kind.replace(/_/g, " ")
}

export function guess(startedAt, usualMs, now) {
    return Math.min(95, Math.round(100 * (1 - Math.exp(-1.6 * Math.max(0, now - startedAt) / usualMs))))
}

export function shortFolder(path) {
    if (path.length <= 38) return path
    const end = path.slice(-37)
    const slash = end.indexOf("/")
    return "…" + (slash < 0 ? end : end.slice(slash))
}
