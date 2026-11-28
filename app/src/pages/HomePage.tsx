import { Link } from 'react-router'

export function HomePage() {
  return (
    <section>
      <h1>DevOps practice site</h1>
      <p>
        A small static site, delivered the way a production product is: CI on
        every pull request, tagged releases, and one build promoted from dev to
        prod.
      </p>
      <p>
        <Link to="/form">Send a message</Link> or{' '}
        <Link to="/status">see which version is running</Link>.
      </p>
    </section>
  )
}
