import { StrictMode } from 'react'
import { createRoot } from 'react-dom/client'
import { BrowserRouter } from 'react-router'
import './index.css'
import { App } from './App.tsx'
import { RuntimeInfoProvider } from './runtime/RuntimeInfoProvider.tsx'

createRoot(document.getElementById('root')!).render(
  <StrictMode>
    <BrowserRouter>
      <RuntimeInfoProvider>
        <App />
      </RuntimeInfoProvider>
    </BrowserRouter>
  </StrictMode>,
)
