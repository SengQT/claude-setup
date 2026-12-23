import { expect, test } from 'claude-code/testing'
import { activeAgents } from '../hooks/register'

const NOW = Date.parse('2026-12-19T10:00:00Z')
const agent = (id: string, status: string, minutesAgo: number) =>
  ({ id, type: 'Explore', description: `task ${id}`, status, startTime: NOW - minutesAgo * 60_000 }) as never

test('only agents at work are listed, oldest first', async () => {
  const rows = activeAgents([agent('new', 'running', 0), agent('done', 'completed', 9), agent('old', 'waiting', 3)], NOW)
  expect(rows.map(r => [r.id, r.ran])).toEqual([['old', '3m'], ['new', '<1m']])
})

test('the sidebar shows a running agent and no slim button', async ($, on) => {
  on('ui.open', () => ({ value: { isPlaced: true } }))
  on('session.usage', () => ({ value: { context: { window: 200000 }, rateLimits: [] } }) as never)
  on('clock.now', () => ({ value: NOW }))
  on('agent.list', () => ({ value: [agent('a1', 'running', 2)] }))
  on('store.get', () => ({ value: [] }))
  on('command.list', () => ({ value: [] }))
  await $.command.run({ command: 'usage-bar', args: '' })
  for (const surface of ['terminal', 'desktop'] as const) {
    const ui = await $.ui.mount({
      plugin: 'usage-bar',
      component: 'Pane',
      requestId: 'usage-bar',
      props: { title: '◔ Usage', isFocused: false, bodyColumns: 40, placement: 'dock', scroll: { offset: 0, bodyRows: 40 }, view: {} },
      surface,
    } as never)
    expect(await ui.find({ type: 'Button', key: 'b-agent-a1' } as never)).toBeTruthy()
    expect(await ui.find({ type: 'Button', key: 'hide' } as never)).toBeFalsy()
    await ui.unmount()
  }
})
