# Adopt the repository that already exists, instead of creating a new one.
# Kept after the import: if the local state is ever lost, the next plan adopts it again.
import {
  to = github_repository.this
  id = "FrontEndDevopsSetup"
}

resource "github_repository" "this" {
  name = "FrontEndDevopsSetup"

  # Rulesets only work on public repositories on GitHub Free (RESEARCH.md section 8).
  visibility = "public"

  # Today's values. These three have no default in the provider:
  # leaving one out would switch that feature off.
  has_issues   = true
  has_projects = true
  has_wiki     = true

  # How pull requests land on main: squash only (D-019).
  # One commit per pull request, each one passed CI, so one revert undoes one change.
  allow_squash_merge = true
  allow_merge_commit = false
  allow_rebase_merge = false

  # The squash commit: title = PR title (GitHub adds " (#N)"), body = PR description.
  squash_merge_commit_title   = "PR_TITLE"
  squash_merge_commit_message = "PR_BODY"

  # GitHub deletes the branch once its pull request is merged.
  delete_branch_on_merge = true

  # Stage 13: secret scanning finds keys and tokens in the code and history;
  # push protection refuses a push that contains one. Both are on today
  # (public repositories get them free); written out so turning one off shows
  # as drift in the next plan.
  security_and_analysis {
    secret_scanning {
      status = "enabled"
    }
    secret_scanning_push_protection {
      status = "enabled"
    }
  }

  # Net 1: a destroy archives the repository instead of deleting it.
  archive_on_destroy = true

  # Net 2: any plan that would destroy it fails.
  lifecycle {
    prevent_destroy = true
  }
}
