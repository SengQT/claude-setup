import { atom, read, update } from 'claude-code'
import type { EngineInterface, Register } from 'claude-code'

import type { Usage } from '../types'

const PANE = 'usage-bar'
const TITLE = '◔ Usage'
const STORE_KEY = 'pins'
const PICK = 'usage-bar-pick'

const usage = atom({ plugin: 'usage-bar', key: 'usage' } as const, null, { shape: 'usage-1' })
const pins = atom({ plugin: 'usage-bar', key: 'pins' } as const, [], { shape: 'pins-1' })
const filter = atom({ plugin: 'usage-bar', key: 'filter' } as const, '')
const isOpen = atom({ plugin: 'usage-bar', key: 'isOpen' } as const, false)
const isSlim = atom({ plugin: 'usage-bar', key: 'isSlim' } as const, false)

const bar = (pct: number, width = 16) => {
  const full = Math.round((Math.min(100, Math.max(0, pct)) / 100) * width)
  return '█'.repeat(full) + '░'.repeat(width - full)
}
const k = (n: number) => (n >= 1000 ? `${Math.round(n / 1000)}k` : `${n}`)

// Time from `now` until an ISO reset time, e.g. "2h 14m", "3d 4h", "now".
export const left = (resetsAt: string, now: number) => {
  const min = Math.ceil((Date.parse(resetsAt) - now) / 60_000)
  if (!(min > 0)) return 'now'
  const d = Math.floor(min / 1440), h = Math.floor((min % 1440) / 60), m = min % 60
  return d > 0 ? `${d}d ${h}h` : h > 0 ? `${h}h ${m}m` : `${m}m`
}

// Time until the prompt cache goes cold, rounded up to the minute: "4m", "<1m", or null when cold.
export const cacheLeft = (expiresAt: number | undefined, now: number) => {
  const ms = (expiresAt ?? 0) - now
  return ms <= 0 ? null : ms < 60_000 ? '<1m' : `${Math.ceil(ms / 60_000)}m`
}

const cacheLine = (u: Usage) => {
  if (!u.cache) return null
  const t = cacheLeft(u.cache.expiresAt, u.checkedAt ?? 0)
  return t ? `🔥 Cache warm: ${t} left (${u.cache.ttl})` : '🧊 Cache cold'
}

// Model / orchestration shortcuts: each fills the prompt, Enter sends it.
const MODEL_CMDS = [
  {
    cmd: '/model opusplan',
    desc: 'Opus plans, Sonnet codes. Shift+Tab into plan mode to plan with Opus; leave it and Sonnet does the work.',
  },
  { cmd: '/agents', desc: 'Create or edit subagents and pick which model each one runs on (e.g. Haiku for search).' },
]

// Pinned projects: each fills the prompt with the command that opens its card.
const PROJECTS = [
  { name: 'NoroClock', cmd: '/noroclock', desc: 'Project card: path, stack, test commands, rules not to break (code: ~/NoroClock).' },
  { name: 'Homelab', cmd: '/homelab', desc: 'Project card: repo, stack, services, rules not to break (repo: SengQT/Homelab).' },
]

async function refresh($: EngineInterface) {
  const u = await $.session.usage()
  const next: Usage = {
    percent: u.context.percent,
    tokens: u.context.tokens,
    window: u.context.window,
    usd: u.cost?.usd,
    limits: u.rateLimits.map(r => ({ kind: r.kind, percentUsed: r.percentUsed, resetsAt: r.resetsAt })),
    cache: u.promptCache && {
      expiresAt: u.promptCache.expiresAt,
      ttl: u.promptCache.ttl,
      recacheTokens: u.promptCache.recacheTokens,
    },
    checkedAt: await $.clock.now(),
  }
  await update($, usage, () => next)
}

async function openPane($: EngineInterface) {
  const slim = await read($, isSlim)
  await update($, isOpen, () => true)
  // 24 is the narrowest dock the engine allows; a width the person dragged still wins.
  return $.ui.open({ id: PANE, title: slim ? '◔' : TITLE, columns: slim ? 24 : 40 })
}

// Width is only applied on open, so reopen to resize.
async function setSlim($: EngineInterface, slim: boolean) {
  await update($, isSlim, () => slim)
  await $.ui.close({ id: PANE })
  await openPane($)
}

// The store (kept across sessions) is the source of truth for pins; the atom only
// mirrors it so the panes redraw. /clear wipes $.state without a session.start.
async function loadPins($: EngineInterface): Promise<string[]> {
  const saved = await $.store.get(STORE_KEY)
  return Array.isArray(saved) ? saved.filter((s): s is string => typeof s === 'string') : []
}

async function savePins($: EngineInterface, fn: (list: string[]) => string[]) {
  const next = fn(await loadPins($))
  await $.store.set(STORE_KEY, next)
  await update($, pins, () => next)
}

async function addPin($: EngineInterface, name: string) {
  await savePins($, list => (list.includes(name) ? list : [...list, name]))
}

// Pickable = everything but built-in commands (skills, plugin and user commands).
async function pickable($: EngineInterface) {
  return (await $.command.list()).filter(c => c.source !== 'builtin')
}

export const register: Register = on => {
  on('session.start', async ($, e, next) => {
    const ran = await next(e)
    await $.command.register({ name: 'usage-bar', description: 'Open the usage & pinned skills sidebar' })
    await $.command.register({ name: 'pin', description: 'Pin a skill to the sidebar: /pin <skill>' })
    await $.command.register({ name: 'unpin', description: 'Unpin a skill: /unpin <skill>' })
    const saved = await loadPins($)
    await update($, pins, () => saved)
    await refresh($)
    // Keep the reset countdown moving while the session sits idle (timers stop on reload).
    $.clock.every(60_000, () => refresh($))
    void openPane($)
    return ran
  })

  // Usage changes when a turn starts/ends; refresh on every busy/idle switch.
  on('session.state', async ($, e, next) => {
    const ran = await next(e)
    await refresh($)
    return ran
  })

  on('command.run', { command: 'usage-bar' }, async $ => {
    await refresh($)
    const r = await openPane($)
    return { text: r.isPlaced ? 'Usage sidebar opened.' : `Usage sidebar waiting: ${r.reason}` }
  })

  // Closed by the person (✕/Esc) or by the toggle: keep the toggle's label in step.
  on('ui.close', async ($, e, next) => {
    if (e.id === PANE) await update($, isOpen, () => false)
    return next(e)
  })

  // Always-there toggle in the band above the prompt.
  on('ui.render', { component: 'AbovePrompt' }, async ($, e, next) => {
    if (e.props.hasSurvey) return next(e)
    const { Box, Button } = $.ui.resolve(e)
    const open = await read($, isOpen)
    return (
      <Box>
        <Button
          key="toggle"
          onPress={() => void (open ? $.ui.close({ id: PANE }) : openPane($))}
        >
          {open ? '◔ Hide sidebar' : '◔ Show sidebar'}
        </Button>
      </Box>
    )
  })

  on('command.run', { command: 'pin' }, async ($, e) => {
    const name = e.args.trim().replace(/^\//, '')
    const known = name !== '' && (await $.command.list()).some(c => c.name === name)
    if (!known) {
      // No name or no exact match: open the picker, filtered by what was typed.
      await update($, filter, () => name)
      await $.ui.open({ id: PICK, title: '📌 Pin a skill', focus: true, closeOnEscape: true })
      return { text: name ? `No exact match for "${name}"; pick one.` : 'Pick a skill to pin.' }
    }
    await addPin($, name)
    return { text: `Pinned /${name}.` }
  })

  on('command.run', { command: 'unpin' }, async ($, e) => {
    const name = e.args.trim().replace(/^\//, '')
    await savePins($, list => list.filter(p => p !== name))
    return { text: `Unpinned /${name}.` }
  })

  on('ui.render', { component: 'Pane', requestId: PANE }, async ($, e) => {
    const { Box, Text, Button } = $.ui.resolve(e)
    const u = await read($, usage)
    await read($, pins) // subscribe: a pin/unpin redraws
    const list = await loadPins($)
    if (await read($, isSlim)) {
      return (
        <Box flexDirection="column">
          <Button key="show" onPress={() => void setSlim($, false)}>
            ◂ Show
          </Button>
          <Text>{u?.percent === undefined ? '◔ –' : `◔ ${Math.round(u.percent)}%`}</Text>
          {(u?.limits ?? []).filter(l => l.kind === 'five_hour' && l.resetsAt).map(l => (
            <Text key="slim-reset" dimColor>⏱ {left(l.resetsAt!, u!.checkedAt ?? 0)}</Text>
          ))}
          {u && cacheLine(u) && <Text dimColor>{cacheLine(u)!.replace(/ left.*/, '')}</Text>}
          {list.map(name => (
            <Button key={`slim-${name}`} onPress={() => void $.prompt.fill({ text: `/${name} ` })}>
              /{name.slice(0, 18)}
            </Button>
          ))}
        </Box>
      )
    }
    const descs = new Map((await $.command.list()).map(c => [c.name, c.description]))
    const items = [
      ...list.map(name => ({ id: `pin-${name}`, label: `/${name}`, fill: `/${name} `, desc: descs.get(name) ?? '' })),
      ...PROJECTS.map(p => ({ id: `proj-${p.name}`, label: p.name, fill: p.cmd, desc: p.desc })),
      ...MODEL_CMDS.map(m => ({ id: `cmd-${m.cmd}`, label: m.cmd, fill: m.cmd, desc: m.desc })),
    ]
    const row = (it: (typeof items)[number]) => (
      <Box key={it.id} hover={{ scope: it.id }}>
        <Button key={`b-${it.id}`} onPress={() => void $.prompt.fill({ text: it.fill })}>
          {it.label}
        </Button>
      </Box>
    )

    return (
      <Box flexDirection="column">
        <Button key="hide" onPress={() => void setSlim($, true)}>
          ▸ Slim
        </Button>
        <Text bold>Context</Text>
        {u?.percent === undefined ? (
          <Text dimColor>No usage yet.</Text>
        ) : (
          <Box flexDirection="column">
            <Text>{bar(u.percent)} {Math.round(u.percent)}%</Text>
            <Text dimColor>{k(u.tokens ?? 0)} / {k(u.window)} tokens</Text>
          </Box>
        )}
        {u?.usd !== undefined && <Text dimColor>Cost ≈ ${u.usd.toFixed(2)}</Text>}
        {(u?.limits ?? []).map(l => (
          <Box key={l.kind} flexDirection="column">
            <Text>
              {l.kind.replace('_', ' ')}: {bar(l.percentUsed, 10)} {Math.round(l.percentUsed)}%
            </Text>
            {l.resetsAt && <Text dimColor>  resets in {left(l.resetsAt, u!.checkedAt ?? 0)}</Text>}
          </Box>
        ))}
        {u && cacheLine(u) && (
          <Box flexDirection="column">
            <Text>{cacheLine(u)}</Text>
            {u.cache?.recacheTokens !== undefined && (
              <Text dimColor>  cold start re-caches ≈{k(u.cache.recacheTokens)} tokens</Text>
            )}
          </Box>
        )}
        <Text> </Text>
        <Text bold>📌 Pinned skills</Text>
        {list.length === 0 && <Text dimColor>None. Use /pin &lt;skill&gt;</Text>}
        {items.filter(it => it.id.startsWith('pin-')).map(row)}
        <Text> </Text>
        <Text bold>📁 Pinned projects</Text>
        {items.filter(it => it.id.startsWith('proj-')).map(row)}
        <Text> </Text>
        <Text bold>🤖 Models</Text>
        {items.filter(it => it.id.startsWith('cmd-')).map(row)}
        <Text> </Text>
        {/* Tooltip line: each one shows only while its button's hover scope is lit. */}
        {items.map(it => (
          <Box key={`tip-${it.id}`} display="none" hover={{ scope: it.id, display: 'flex' }}>
            <Text dimColor wrap="wrap">ℹ {it.desc || 'No description.'}</Text>
          </Box>
        ))}
      </Box>
    )
  })

  on('ui.render', { component: 'Pane', requestId: PICK }, async ($, e) => {
    const { Box, Text, Button, Input } = $.ui.resolve(e)
    const raw = await read($, filter)
    const q = raw.toLowerCase()
    await read($, pins)
    const pinned = await loadPins($)
    const all = await pickable($)
    const hits = all.filter(c => !q || c.name.toLowerCase().includes(q) || c.description.toLowerCase().includes(q))
    const room = Math.max(1, (e.viewport?.rows ?? 24) - 6)
    const pick = async (name: string) => {
      await addPin($, name)
      await $.ui.close({ id: PICK })
    }

    return (
      <Box flexDirection="column">
        <Input
          key="filter"
          placeholder="Type to filter, Enter pins the first"
          value={raw}
          autoFocus
          onInput={v => void update($, filter, () => v)}
          onSubmit={() => void (hits[0] && pick(hits[0].name))}
        />
        {hits.length === 0 && <Text dimColor>No match.</Text>}
        {hits.slice(0, room).map(c => (
          <Button key={c.name} onPress={() => void pick(c.name)}>
            {pinned.includes(c.name) ? '✓ ' : ''}/{c.name} <Text dimColor>{c.description.slice(0, 50)}</Text>
          </Button>
        ))}
        {hits.length > room && <Text dimColor>+{hits.length - room} more, keep typing</Text>}
      </Box>
    )
  })
}
