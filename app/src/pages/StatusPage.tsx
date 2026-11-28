import { useRuntimeInfo } from '../runtime/runtimeInfoContext.ts'

export function StatusPage() {
  const { config, build } = useRuntimeInfo()

  return (
    <section>
      <h1>Status</h1>
      <dl className="status-list">
        <dt>Environment</dt>
        <dd>{config.environment}</dd>
        <dt>Version</dt>
        <dd>{build.version}</dd>
        <dt>Commit</dt>
        <dd>{build.commit}</dd>
      </dl>
      <p>
        The same values are plain files, for scripts and smoke tests:{' '}
        <a href="/config.json">/config.json</a> and{' '}
        <a href="/build-info.json">/build-info.json</a>.
      </p>
    </section>
  )
}
