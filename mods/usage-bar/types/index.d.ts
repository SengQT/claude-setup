export type Usage = {
  percent?: number
  tokens?: number
  window: number
  usd?: number
  limits: { kind: string; percentUsed: number; resetsAt?: string }[]
  /** The prompt cache: when it goes cold (ms since epoch), its TTL, tokens a cold start re-caches. */
  cache?: { expiresAt?: number; ttl: '5m' | '1h'; recacheTokens?: number }
  /** When these figures were read (ms since epoch); the reset countdown counts from it. */
  checkedAt?: number
}

/** One agent still at work, as the sidebar lists it. */
export type AgentRow = { id: string; type: string; task: string; ran: string }

export type Note = { id: string; title: string; info: string }

declare module 'claude-code' {
  interface PluginState {
    'usage-bar': { usage: Shaped<Usage | null>; pins: Shaped<string[]>; notes: Shaped<Note[]>; filter: string; isOpen: boolean; agents: Shaped<AgentRow[]> }
  }
}
