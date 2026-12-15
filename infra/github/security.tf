# Stage 13: GitHub watches the dependencies for known vulnerabilities.
# Both are free on public repositories. Both were off on 2026-12-14.

# Dependabot alerts: GitHub compares app/package-lock.json and the workflow
# actions with its advisory database, and opens an alert for each match.
resource "github_repository_vulnerability_alerts" "this" {
  repository = github_repository.this.name
  enabled    = true
}

# Dependabot security updates: for an alert that has a fixed version, a pull
# request with the fix. It goes through CI and review like any other change.
# The routine version updates are a separate thing: .github/dependabot.yml.
resource "github_repository_dependabot_security_updates" "this" {
  repository = github_repository.this.name
  enabled    = true

  depends_on = [github_repository_vulnerability_alerts.this] # needs the alerts on first
}
