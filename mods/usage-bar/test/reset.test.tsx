import { expect, test } from 'claude-code/testing'
import { left } from '../hooks/register'

const NOW = Date.parse('2026-12-19T10:00:00Z')

test('reset countdown formats minutes, hours and days', async () => {
  expect(left('2026-12-19T10:00:30Z', NOW)).toBe('1m')
  expect(left('2026-12-19T10:45:00Z', NOW)).toBe('45m')
  expect(left('2026-12-19T12:14:00Z', NOW)).toBe('2h 14m')
  expect(left('2026-12-22T14:00:00Z', NOW)).toBe('3d 4h')
  expect(left('2026-12-19T09:00:00Z', NOW)).toBe('now')
  expect(left('not a date', NOW)).toBe('now')
})
