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

# Stage 9: release tags (v1.0.0, v1.0.1 ...). The release workflow creates one
# per version. After that nobody, admins included, can move or delete it, so a
# version always names the same commit. The artifact bucket makes the same
# promise for the files (infra/bootstrap/buckets.tf).
resource "github_repository_ruleset" "release_tags" {
  name        = "protect-release-tags"
  repository  = github_repository.this.name
  target      = "tag"
  enforcement = "active"

  conditions {
    ref_name {
      include = ["refs/tags/v*"]
      exclude = []
    }
  }

  rules {
    update           = true # a tag can't be moved to another commit
    deletion         = true # or deleted
    non_fast_forward = true
  }
}
