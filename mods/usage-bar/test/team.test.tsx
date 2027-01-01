import type { On } from 'claude-code'
import { expect, test } from 'claude-code/testing'
import { clickIn, finishedNow, folderName, teamRows, timesIn, usualMs, wholeTeam } from '../hooks/register'

const agent = (id: string, status: string, startTime = 0, type = 'Explore') =>
  ({ id, type, description: `task ${id}`, status, startTime, tokenCount: 5 }) as never

test('agents get a name each, and keep it when another one leaves', async () => {
  const first = teamRows([], [agent('a', 'running', 1), agent('b', 'running', 2), agent('c', 'running', 3, 'custom')], 10)
  expect(first.map(r => r.who)).toEqual(['Scout', 'Scout 2', 'custom'])
  const second = teamRows(first, [agent('b', 'running', 2)], 60_000)
  expect(teamRows(second, [agent('b', 'running', 2)], 70_000).map(r => r.who)).toEqual(['Scout 2'])
})

test('an ended agent shows how it ended for 8 seconds, then leaves', async () => {
  const live = teamRows([], [agent('a', 'running'), agent('b', 'running'), agent('c', 'running')], 0)
  const after = [agent('a', 'completed'), agent('b', 'failed')]
  const ended = teamRows(live, after, 1_000)
  expect(ended.map(r => r.state)).toEqual(['done', 'failed', 'ended'])
  expect(teamRows(ended, after, 8_999).length).toBe(3)
  expect(teamRows(ended, after, 9_000)).toEqual([])
})

test('the usual time is the middle of past runs, and only a finished agent counts', async () => {
  expect(usualMs({}, 'Explore')).toBe(120_000)
  expect(usualMs({ Explore: [9_000, 1_000, 5_000] }, 'Explore')).toBe(5_000)
  expect(timesIn({ Explore: [5, 'x', -1, 0], Plan: 3 })).toEqual({ Explore: [5], Plan: [] })
  expect(timesIn('broken')).toEqual({})
  const live = teamRows([], [agent('a', 'running'), agent('b', 'running'), agent('c', 'running')], 0)
  const after = teamRows(live, [agent('a', 'completed'), agent('b', 'failed')], 4_000)
  expect(finishedNow(live, after)).toEqual([{ type: 'Explore', ms: 4_000 }])
  expect(finishedNow(after, after)).toEqual([])
})

test('the whole team is always listed, working or not, in a fixed order', async () => {
  const shown = (rows: Parameters<typeof wholeTeam>[0]) => wholeTeam(rows).map(r => `${r.who} ${r.state}`)
  const off = ['Scout off', 'Archie off', 'Mason off', 'Paige off', 'Dash off', 'Dot off']
  expect(shown([])).toEqual(off)
  const rows = teamRows([], [agent('x', 'running', 1, 'custom'), agent('m', 'running', 2, 'claude'), agent('n', 'running', 3, 'general-purpose')], 5)
  expect(shown(rows)).toEqual([...off.slice(0, 2), 'Mason working', 'Mason 2 working', ...off.slice(3), 'custom working'])
  expect(shown(rows.filter(r => r.who === 'Mason 2'))).toEqual([...off.slice(0, 3), 'Mason 2 working', ...off.slice(3)])
})

test('agents that ended before this chat was watched are not shown', async () => {
  expect(teamRows([], [agent('old', 'completed')], 0)).toEqual([])
})

const setup = (on: On, surface: 'terminal' | null, projects?: string) => {
  const files: Record<string, string> = {}
  const stored: Record<string, unknown> = { notes: [{ id: '1', title: 'Call', info: 'Call the bank' }], pins: ['council'] }
  const opened: Record<string, string>[] = []
  const filled: string[] = []
  const viewed: unknown[] = []
  const toasts: string[] = []
  const waiting: ((piece: unknown) => void)[] = []
  let closed = 0
  const env: Record<string, string> = { XDG_RUNTIME_DIR: '/run/me', WAYLAND_DISPLAY: 'wayland-1', HOME: '/home/me' }
  on('env.get', (_, e) => ({ value: env[(e as { name: string }).name] }) as never)
  on('process.hookEnv', () => ({ value: { CLAUDE_PID: '42' } }) as never)
  on('process.open', (_, e) => {
    opened.push((e as unknown as { env: Record<string, string> }).env)
    return { value: { token: `t${opened.length}` } } as never
  })
  on('process.read', () => new Promise(resolve => waiting.push(piece => resolve({ value: piece } as never))) as never)
  on('process.close', () => {
    closed++
    return { value: undefined } as never
  })
  on('fs.exists', (_, e) => ({ value: projects !== undefined && (e as { path: string }).path === PROJECTS }) as never)
  on('fs.read', () => ({ value: projects }) as never)
  on('fs.write', (_, e) => {
    const { path, text } = e as unknown as { path: string; text: string }
    files[path] = text
    return { value: undefined } as never
  })
  on('fs.rename', (_, e) => {
    const { from, to } = e as unknown as { from: string; to: string }
    files[to] = files[from] as string
    delete files[from]
    return { value: undefined } as never
  })
  on('fs.remove', (_, e) => {
    delete files[(e as { path: string }).path]
    return { value: undefined } as never
  })
  on('session.start', () => ({ cwd: '/home/me/shop' }))
  on('session.end', () => ({ sessionId: 's' }))
  on('session.surface', () => ({ value: surface }) as never)
  on('session.cwd', () => ({ value: '/home/me/shop' }) as never)
  on('session.info', () => ({ value: { transcriptPath: '', state: { status: 'busy' } } }) as never)
  on('session.usage', () => ({ value: { context: { window: 200000 }, rateLimits: [] } }) as never)
  on('store.get', (_, e) => ({ value: stored[e.key], version: 1 }) as never)
  on('store.set', (_, e) => {
    stored[e.key] = e.value
    return { value: { isSet: true, version: 2 } } as never
  })
  on('prompt.fill', (_, e) => {
    filled.push((e as { text: string }).text)
    return { isFilled: true } as never
  })
  on('ui.view', (_, e) => {
    viewed.push((e as { agentId?: string }).agentId)
    return { value: {} } as never
  })
  on('ui.toast', (_, e) => {
    toasts.push(JSON.stringify(e))
    return { value: undefined }
  })
  on('agent.list', () => ({ value: [agent('a', 'running')] }))
  on('clock.now', () => ({ value: 1000 }))
  on('clock.every', () => ({ value: undefined }) as never)
  on('command.register', () => ({ value: {} }) as never)
  on('command.list', () => ({ value: [{ name: 'council', description: 'Reviews', source: 'user' }, { name: 'deslop', description: 'x', source: 'user' }] }) as never)
  const until = async (isTrue: () => boolean) => {
    for (let i = 0; i < 5000 && !isTrue(); i++) await Promise.resolve()
  }
  const say = async (piece: unknown) => {
    await until(() => waiting.length > 0)
    waiting.shift()?.(piece)
  }
  return { files, stored, opened, filled, viewed, toasts, say, until, closes: () => closed }
}
const start = { cwd: '/home/me/shop', source: 'startup' } as never
const PROJECTS = '/home/me/.claude/ai-team-projects.json'
const STATUS = '/run/me/ai-team/42.json'
const band = {
  plugin: 'usage-bar',
  component: 'AbovePrompt',
  props: { hasSurvey: false, isCollapsed: false, isWorking: false, maxRows: 5, bodyColumns: 60, scroll: { offset: 0, bodyRows: 5 }, view: {} },
  surface: 'terminal',
} as never

test('a chat opens its own window with everything in it, and cleans up at the end', async ($, on) => {
  const t = setup(on, 'terminal')
  await $.session.start(start)
  const status = JSON.parse(t.files[STATUS] as string)
  expect(status.agents.length).toBe(6)
  expect([status.project, status.state, status.agents[0].who, status.notes[0].title]).toEqual(['shop', 'busy', 'Scout', 'Call'])
  expect(status.pins).toEqual([{ name: '/council', fill: '/council ', about: 'Reviews' }])
  expect([status.projects, t.toasts]).toEqual([[], []])
  expect(status.folder).toBe('~/shop')
  expect([status.busySince, status.usualMs, status.agents[0].usualMs]).toEqual([1000, 120_000, 120_000])
  expect(t.opened.map(e => e.AI_TEAM_CHAT)).toEqual(['42'])
  await $.session.end({ reason: 'clear', sessionId: 's', resume: {} } as never)
  expect([Object.keys(t.files), t.closes()]).toEqual([[STATUS], 0])
  await $.session.end({ reason: 'prompt_input_exit', sessionId: 's', resume: {} } as never)
  expect([t.files, t.closes()]).toEqual([{}, 1])
})

test('pinned projects come from the file in the home folder', async ($, on) => {
  const shop = [{ name: 'Shop', fill: '/shop', about: 'Card' }]
  const t = setup(on, 'terminal', JSON.stringify(shop))
  await $.session.start(start)
  expect(JSON.parse(t.files[STATUS] as string).projects).toEqual(shop)
})

for (const broken of ['{', '{}', '[{"name":"Shop"}]'])
  test(`a broken project file still opens the window and says so: ${broken}`, async ($, on) => {
    const t = setup(on, 'terminal', broken)
    await $.session.start(start)
    expect(JSON.parse(t.files[STATUS] as string).projects).toEqual([])
    expect([t.opened.length, t.toasts.length]).toEqual([1, 1])
    expect(t.toasts[0]).toContain('Pinned projects not loaded')
  })

test('a run without a screen writes nothing and opens nothing', async ($, on) => {
  const t = setup(on, null)
  await $.session.start(start)
  expect([t.files, t.opened]).toEqual([{}, []])
})

test('clicks in the window reach this chat, also when a line arrives in two pieces', async ($, on) => {
  const t = setup(on, 'terminal')
  await $.session.start(start)
  await t.say({ stream: 'stdout', text: ' INFO: loaded\n DEBUG qml: AI_TEAM {"fill":"/coun' })
  await t.say({ stream: 'stdout', text: 'cil "}\n DEBUG qml: AI_TEAM {"done":"1"}\n' })
  await t.until(() => (t.stored.notes as unknown[]).length === 0)
  expect(t.filled).toEqual(['/council '])
  expect(t.stored.notes).toEqual([])
})

test('/usage-bar closes the window, opens it again, and opens it after the person closed it', async ($, on) => {
  const t = setup(on, 'terminal')
  await $.session.start(start)
  const toggle = () => $.command.run({ command: 'usage-bar', args: '' })
  await toggle()
  expect([t.opened.length, t.closes()]).toEqual([1, 1])
  await toggle()
  expect([t.opened.length, t.closes()]).toEqual([2, 1])
  await t.say({ exit: { code: 0, signal: null } })
  await t.say({ exit: { code: 0, signal: null } })
  await t.until(() => false)
  await toggle()
  expect([t.opened.length, t.closes()]).toEqual([3, 1])
})

test('the button opens the window', async ($, on) => {
  const t = setup(on, 'terminal')
  const ui = await $.ui.mount(band)
  void t.say({ exit: { code: 0, signal: null } })
  await ui.press({ key: 'toggle' } as never)
  expect(t.opened.length).toBe(1)
  await ui.unmount()
})

test('/team opens an agent by name, and the main chat without one', async ($, on) => {
  const t = setup(on, 'terminal')
  await $.session.start(start)
  for (const args of ['scout', 'nobody', '']) await $.command.run({ command: 'team', args })
  expect(t.viewed).toEqual(['a', undefined])
})

test('/pin and /unpin change only the skill named', async ($, on) => {
  const t = setup(on, 'terminal')
  await $.command.run({ command: 'pin', args: 'deslop' })
  expect(t.stored.pins).toEqual(['council', 'deslop'])
  await $.command.run({ command: 'unpin', args: 'council' })
  expect(t.stored.pins).toEqual(['deslop'])
})

test('only the own home folder is shortened', async () => {
  expect(folderName('/home/me', '/home/me')).toBe('~')
  expect(folderName('/home/meg/x', '/home/me')).toBe('/home/meg/x')
  expect(folderName('/etc', undefined)).toBe('/etc')
})

test('other window output is not a click', async () => {
  expect(clickIn('WARN: something')).toBe(null)
  expect(clickIn('AI_TEAM {"other":1}')).toBe(null)
})
