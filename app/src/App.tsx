import { NavLink, Route, Routes } from 'react-router'
import { FormPage } from './pages/FormPage.tsx'
import { HomePage } from './pages/HomePage.tsx'
import { NotFoundPage } from './pages/NotFoundPage.tsx'
import { StatusPage } from './pages/StatusPage.tsx'

export function App() {
  return (
    <>
      <header className="site-header">
        <nav aria-label="Main">
          <NavLink to="/" end>
            Home
          </NavLink>
          <NavLink to="/form">Contact</NavLink>
          <NavLink to="/status">Status</NavLink>
        </nav>
      </header>

      <main className="page">
        <Routes>
          <Route path="/" element={<HomePage />} />
          <Route path="/form" element={<FormPage />} />
          <Route path="/status" element={<StatusPage />} />
          <Route path="*" element={<NotFoundPage />} />
        </Routes>
      </main>
    </>
  )
}
