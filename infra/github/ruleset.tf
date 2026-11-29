# The rules for main. They apply to everyone, admins included:
# there is no bypass_actors block, so nobody can skip them.
resource "github_repository_ruleset" "main" {
  name        = "protect-main"
  repository  = github_repository.this.name
  target      = "branch"
  enforcement = "active"

  conditions {
    ref_name {
      include = ["~DEFAULT_BRANCH"] # whatever the default branch is, even after a rename
      exclude = []
    }
  }

  rules {
    deletion         = true # nobody can delete main
    non_fast_forward = true # no force pushes: main's history can't be rewritten

    # Every change reaches main through a pull request.
    pull_request {
      required_approving_review_count = var.required_approvals
    }

    # CI must pass before a merge, and only GitHub Actions can report it.
    required_status_checks {
      required_check {
        context        = "ci-success"
        integration_id = 15368 # the GitHub Actions app
      }

      # The branch must contain the latest main, so what was tested is what lands.
      strict_required_status_checks_policy = true
    }
  }
}
