// The two plain files the app reads when it starts. They are its contract with the pipeline:
//   /build-info.json  written by the build (stage 9): which version this artifact is.
//   /config.json      written by the deploy job (stage 10): which environment it runs in.
// Both are plain JSON, so a smoke test can read them with curl, without running JavaScript.
// The copies in public/ are local defaults (DECISIONS.md D-015).

export const ENVIRONMENTS = ['local', 'dev', 'prod'] as const
export type Environment = (typeof ENVIRONMENTS)[number]

export type RuntimeConfig = { environment: Environment }
export type BuildInfo = { version: string; commit: string }
export type RuntimeInfo = { config: RuntimeConfig; build: BuildInfo }

function isRecord(value: unknown): value is Record<string, unknown> {
  return typeof value === 'object' && value !== null && !Array.isArray(value)
}

function isEnvironment(value: unknown): value is Environment {
  return (
    typeof value === 'string' &&
    (ENVIRONMENTS as readonly string[]).includes(value)
  )
}

function isNonEmptyString(value: unknown): value is string {
  return typeof value === 'string' && value.trim() !== ''
}

// Never trust a fetched file: check its shape, and fail with a clear message.
export function parseConfig(value: unknown): RuntimeConfig {
  if (!isRecord(value) || !isEnvironment(value.environment)) {
    throw new Error(
      `config.json: "environment" must be one of ${ENVIRONMENTS.join(', ')}`,
    )
  }
  return { environment: value.environment }
}

export function parseBuildInfo(value: unknown): BuildInfo {
  if (
    !isRecord(value) ||
    !isNonEmptyString(value.version) ||
    !isNonEmptyString(value.commit)
  ) {
    throw new Error(
      'build-info.json: "version" and "commit" must be non-empty strings',
    )
  }
  return { version: value.version, commit: value.commit }
}

async function fetchJson(path: string): Promise<unknown> {
  // no-store: the browser always asks for a fresh copy, so a new deploy shows at once.
  const response = await fetch(path, { cache: 'no-store' })
  if (!response.ok) {
    throw new Error(`${path}: HTTP ${response.status}`)
  }
  // A missing file can come back as index.html with status 200,
  // so check the type before parsing.
  const type = response.headers.get('content-type') ?? ''
  if (!type.includes('application/json')) {
    throw new Error(`${path}: expected JSON, got ${type || 'no content type'}`)
  }
  return response.json()
}

export async function loadRuntimeInfo(): Promise<RuntimeInfo> {
  const [config, build] = await Promise.all([
    fetchJson('/config.json').then(parseConfig),
    fetchJson('/build-info.json').then(parseBuildInfo),
  ])
  return { config, build }
}
