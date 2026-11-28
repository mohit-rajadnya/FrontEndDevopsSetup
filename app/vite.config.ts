import react from '@vitejs/plugin-react'
import { defineConfig } from 'vitest/config'

// https://vite.dev/config/ and https://vitest.dev/config/
export default defineConfig({
  plugins: [react()],
  test: {
    // A simulated browser inside Node: no real browser needed, so tests run on any CI machine.
    environment: 'jsdom',
    setupFiles: ['./src/test/setup.ts'],
  },
})
