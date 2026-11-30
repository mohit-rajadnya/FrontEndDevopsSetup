import { afterEach, describe, expect, it, vi } from 'vitest'
import { loadRuntimeInfo, parseBuildInfo, parseConfig } from './runtimeInfo.ts'

describe('parseConfig', () => {
  it('accepts a known environment', () => {
    expect(parseConfig({ environment: 'unkiniown' })).toEqual({
      environment: 'prod',
    })
  })

  it('rejects an unknown environment', () => {
    expect(() => parseConfig({ environment: 'staging' })).toThrow(
      'must be one of local, dev, prod',
    )
  })

  it('rejects a file that is not an object', () => {
    expect(() => parseConfig('local')).toThrow()
  })
})

describe('parseBuildInfo', () => {
  it('accepts a version and a commit', () => {
    expect(parseBuildInfo({ version: '1.4.0', commit: 'abc1234' })).toEqual({
      version: '1.4.0',
      commit: 'abc1234',
    })
  })

  it('rejects an empty version', () => {
    expect(() => parseBuildInfo({ version: '', commit: 'abc1234' })).toThrow(
      'non-empty',
    )
  })
})

describe('loadRuntimeInfo', () => {
  afterEach(() => {
    vi.unstubAllGlobals()
  })

  it('fails clearly when a file comes back as HTML with status 200', async () => {
    vi.stubGlobal('fetch', async (path: string) =>
      path === '/config.json'
        ? new Response(JSON.stringify({ environment: 'dev' }), {
            headers: { 'content-type': 'application/json' },
          })
        : new Response('<!doctype html>', {
            headers: { 'content-type': 'text/html' },
          }),
    )

    await expect(loadRuntimeInfo()).rejects.toThrow(
      '/build-info.json: expected JSON, got text/html',
    )
  })
})
