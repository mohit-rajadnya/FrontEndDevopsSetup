import { createContext, useContext } from 'react'
import type { RuntimeInfo } from './runtimeInfo.ts'

// Makes the loaded values available to every page.
export const RuntimeInfoContext = createContext<RuntimeInfo | null>(null)

export function useRuntimeInfo(): RuntimeInfo {
  const info = useContext(RuntimeInfoContext)
  if (info === null) {
    throw new Error('useRuntimeInfo must be used inside <RuntimeInfoProvider>')
  }
  return info
}
