import { expect, test } from 'claude-code/testing'
import { cacheLeft } from '../hooks/register'

const NOW = Date.parse('2026-12-19T10:00:00Z')

test('cache countdown rounds up to the minute and goes cold at expiry', async () => {
  expect(cacheLeft(NOW + 4 * 60_000 + 1, NOW)).toBe('5m')
  expect(cacheLeft(NOW + 4 * 60_000, NOW)).toBe('4m')
  expect(cacheLeft(NOW + 30_000, NOW)).toBe('<1m')
  expect(cacheLeft(NOW, NOW)).toBe(null)
  expect(cacheLeft(undefined, NOW)).toBe(null)
})
