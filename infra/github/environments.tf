# Stage 7: the GitHub half of the keyless login. The AWS half, the roles that
# trust these environments, is in infra/bootstrap/pipeline_roles.tf.
#
# A job that names an environment gets a token whose subject ends in
# ":environment:<name>". GitHub starts such a job only after the environment's
# rules pass: the right branch, and for prod, your approval.

locals {
  environments = {
    dev  = { needs_approval = false } # deploys by itself after every merge
    prod = { needs_approval = true }  # waits for you
  }
}

# The reviewer for prod. GitHub wants the numeric user ID; this looks it up.
data "github_user" "reviewer" {
  username = "mohit-rajadnya"
}

resource "github_repository_environment" "this" {
  for_each = local.environments

  repository  = github_repository.this.name
  environment = each.key

  # The rules bind admins too, like the ruleset on main (D-020). The provider's
  # default (true) would let an admin, you, skip the approval with one click.
  can_admins_bypass = false

  # Off: you are the only reviewer, and you start the runs you approve.
  # A team would turn it on, so nobody can approve their own deploy.
  prevent_self_review = false

  dynamic "reviewers" {
    for_each = each.value.needs_approval ? [1] : []

    content {
      users = [data.github_user.reviewer.id]
    }
  }

  # Only branches named by a rule below may deploy. Not "protected branches
  # only": GitHub counts classic branch protection there, not rulesets, and
  # with none at all it lets every branch deploy.
  deployment_branch_policy {
    protected_branches     = false
    custom_branch_policies = true
  }
}

# The one rule for both environments: only main. The AWS roles check the same
# branch (ref = refs/heads/main), so loosening one side alone opens nothing.
resource "github_repository_environment_deployment_policy" "main" {
  for_each = github_repository_environment.this

  repository     = github_repository.this.name
  environment    = each.value.environment
  branch_pattern = "main"
}
