# GitHub Actions settings for this repository.
# A group of settings, not an object of its own: "create" just writes them, so no import.
resource "github_actions_repository_permissions" "this" {
  repository = github_repository.this.name

  # Today's values: Actions on, any action allowed.
  enabled         = true
  allowed_actions = "all"

  # Every `uses:` must name a full commit SHA. A tag can be moved to other code; a SHA can't.
  sha_pinning_required = true
}

# Provider gap (D-018): the provider has no resource for the fork pull request
# approval setting, so it is set with one command, run after the apply:
#
#   gh api -X PUT repos/mohit-rajadnya/FrontEndDevopsSetup/actions/permissions/fork-pr-contributor-approval -f approval_policy=all_external_contributors
#
# Check it (expect "all_external_contributors"):
#
#   gh api repos/mohit-rajadnya/FrontEndDevopsSetup/actions/permissions/fork-pr-contributor-approval
#
# terraform plan can't see drift on this one setting.
