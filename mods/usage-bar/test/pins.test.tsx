import { expect, test } from 'claude-code/testing'

const PANE = {
  plugin: 'usage-bar',
  component: 'Pane',
  requestId: 'usage-bar',
  props: { title: '◔ Usage', isFocused: false, bodyColumns: 40, placement: 'dock', scroll: { offset: 0, bodyRows: 40 }, view: {} },
} as const

// After /clear the session state is empty and session.start does not run again:
// the pins must still come from the store.
test('saved pins show with empty session state, and a new pin keeps them', async ($, on) => {
  let stored: unknown = ['deslop', 'graphify']
  on('store.get', () => ({ value: stored }))
  on('store.set', (_, e) => {
    stored = (e as { value: unknown }).value
    return { value: { version: 2 } }
  })
  on('command.list', () => ({ value: [{ name: 'leanrea', description: 'x', source: 'user' }] }))

  for (const surface of ['terminal', 'desktop'] as const) {
    const ui = await $.ui.mount({ ...PANE, surface } as never)
    expect(await ui.find({ type: 'Button', key: 'b-pin-deslop' } as never)).toBeTruthy()
    expect(await ui.find({ type: 'Button', key: 'b-pin-graphify' } as never)).toBeTruthy()
    await ui.unmount()
  }

  await $.command.run({ command: 'pin', args: 'leanrea' })
  expect(stored).toEqual(['deslop', 'graphify', 'leanrea'])
})
