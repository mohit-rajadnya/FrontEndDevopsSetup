import { useEffect, useState, type ReactNode } from 'react'
import { loadRuntimeInfo, type RuntimeInfo } from './runtimeInfo.ts'
import { RuntimeInfoContext } from './runtimeInfoContext.ts'

type LoadState =
  | { status: 'loading' }
  | { status: 'error'; message: string }
  | { status: 'ready'; info: RuntimeInfo }

// Loads the two files once, then shows one of three states:
// loading, a clear error screen (never a blank page), or the app.
export function RuntimeInfoProvider({ children }: { children: ReactNode }) {
  const [state, setState] = useState<LoadState>({ status: 'loading' })

  useEffect(() => {
    let active = true
    loadRuntimeInfo()
      .then((info) => {
        if (active) setState({ status: 'ready', info })
      })
      .catch((error: unknown) => {
        const message = error instanceof Error ? error.message : String(error)
        console.error('Could not load runtime info:', message)
        if (active) setState({ status: 'error', message })
      })
    return () => {
      active = false
    }
  }, [])

  if (state.status === 'loading') {
    return (
      <p className="page" role="status">
        Loading…
      </p>
    )
  }

  if (state.status === 'error') {
    return (
      <section className="page" role="alert">
        <h1>The site could not start</h1>
        <p>It could not load its settings. Please try again in a few minutes.</p>
        <p className="error-detail">{state.message}</p>
      </section>
    )
  }

  return (
    <RuntimeInfoContext.Provider value={state.info}>
      {children}
    </RuntimeInfoContext.Provider>
  )
}
