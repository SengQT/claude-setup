import type { On } from 'claude-code'
import { expect, test } from 'claude-code/testing'

const PANE = {
  plugin: 'usage-bar',
  component: 'Pane',
  requestId: 'usage-bar',
  props: { title: '◔ Usage', isFocused: false, bodyColumns: 40, placement: 'dock', scroll: { offset: 0, bodyRows: 40 }, view: {} },
} as const

const setup = (on: On, answers: { complete?: () => unknown; fork?: () => unknown; otherSession?: unknown[] }): Record<string, unknown> => {
  const stored: Record<string, unknown> = {}
  let version = 0
  let now = 1000
  on('store.get', (_, e) => ({ value: stored[e.key], version }) as never)
  on('store.set', (_, e) => {
    if (answers.otherSession && version === 0) {
      stored[e.key] = answers.otherSession
      return { value: { isSet: false, version: ++version } } as never
    }
    stored[e.key] = e.value
    return { value: { isSet: true, version: ++version } } as never
  })
  on('clock.now', () => ({ value: now++ }))
  on('command.list', () => ({ value: [] }))
  on('ui.toast', () => ({ value: undefined }))
  on('model.complete', () => ({ value: answers.complete?.() }) as never)
  on('model.fork', () => ({ value: answers.fork?.() }) as never)
  return stored
}
const usage = { input_tokens: 1, output_tokens: 1, cache_creation_input_tokens: 0, cache_read_input_tokens: 0 }
const answered = (text: string) => ({ isAnswered: true, text, usage })
const failed = { isAnswered: false, reason: 'empty-reply', usage }

test('a note keeps its text, shows by title with a hover line, and goes away when done', async ($, on) => {
  const stored = setup(on, { complete: () => answered('Finish homelab backup') })
  await $.command.run({ command: 'next', args: 'finish the backup script in ~/lab and test a restore' })
  expect(stored.notes).toEqual([
    { id: '1000', title: 'Finish homelab backup', info: 'finish the backup script in ~/lab and test a restore' },
  ])
  for (const surface of ['terminal', 'desktop'] as const) {
    const ui = await $.ui.mount({ ...PANE, surface } as never)
    expect(await ui.find({ type: 'Button', key: 'b-note-1000' } as never)).toBeTruthy()
    expect(await ui.find({ key: 'tip-note-1000' } as never)).toBeTruthy()
    if (surface === 'desktop') await ui.press({ key: 'done-1000' } as never)
    await ui.unmount()
  }
  expect(stored.notes).toEqual([])
})

test('a failed title call still saves the note', async ($, on) => {
  const stored = setup(on, { complete: () => failed })
  await $.command.run({ command: 'next', args: 'call the bank' })
  expect(stored.notes).toEqual([{ id: '1000', title: 'call the bank', info: 'call the bank' }])
})

test('the note is stored before the title arrives, and a race with another session keeps both', async ($, on) => {
  const seen: unknown[] = []
  const stored = setup(on, {
    complete: () => {
      seen.push(...(stored.notes as { info: string }[]).map(n => n.info))
      return answered('***\n')
    },
    otherSession: [{ id: 'other', title: 'Other', info: 'from another session' }],
  })
  await $.command.run({ command: 'next', args: 'water plants' })
  expect(seen).toEqual(['from another session', 'water plants'])
  expect((stored.notes as { title: string }[]).map(n => n.title)).toEqual(['Other', 'Note'])
})

test('/next alone saves where the chat stands', async ($, on) => {
  const stored = setup(on, { fork: () => answered('**Fix login bug**\n\nIn ~/Aws-final. Run the tests next.') })
  await $.command.run({ command: 'next', args: '' })
  expect(stored.notes).toEqual([{ id: '1000', title: 'Fix login bug', info: 'In ~/Aws-final. Run the tests next.' }])
})

test('/next alone saves nothing when the chat cannot be summed up', async ($, on) => {
  const stored = setup(on, { fork: () => failed })
  await $.command.run({ command: 'next', args: '' })
  expect(stored.notes).toBe(undefined)
})
