# Stage 7: the AWS half of the keyless login from GitHub Actions.
# The GitHub half (the environments dev and prod) is in infra/github.
#
# These roles are created from the laptop, never by the pipeline. A pipeline
# that could change its own roles could give itself any permission.

locals {
  # The start of the subject in every token GitHub makes for this repository.
  # It holds numeric IDs, not only names (GitHub's "immutable subject", used
  # for repositories made after 15 July 2026). If this repository were deleted,
  # a new one with the same name would get a new ID and match nothing here.
  # Read it with: gh api repos/mohit-rajadnya/FrontEndDevopsSetup/actions/oidc/customization/sub
  github_subject = "repo:mohit-rajadnya@72739396/FrontEndDevopsSetup@1472735240"

  # One role per kind of job. Each trusts only the subjects listed, and, when
  # ref is set, only that branch. Pull requests have no fixed branch: ref null.
  pipeline_roles = {
    plan = {
      # Pull requests, and jobs on main with no environment: the prod plan after
      # a merge (stage 8) and the daily drift check (stage 13). Read-only.
      subjects = [
        "${local.github_subject}:pull_request",
        "${local.github_subject}:ref:refs/heads/main",
      ]
      ref         = null
      description = "GitHub Actions, pull requests and main: terraform plan. Read-only."
    }
    publish = {
      # The build job on main (stage 9): it uploads builds and releases.
      subjects    = ["${local.github_subject}:ref:refs/heads/main"]
      ref         = "refs/heads/main"
      description = "GitHub Actions, jobs on main with no environment: upload builds and releases."
    }
    deploy-dev = {
      subjects    = ["${local.github_subject}:environment:dev"]
      ref         = "refs/heads/main"
      description = "GitHub Actions, jobs in the dev environment, from main: change dev."
    }
    deploy-prod = {
      subjects    = ["${local.github_subject}:environment:prod"]
      ref         = "refs/heads/main"
      description = "GitHub Actions, jobs in the prod environment, from main: change prod."
    }
  }
}

# GitHub's token issuer, registered in this account. It already exists: it was
# made on 2026-08-26 for an earlier project, and an account can hold only one
# provider per URL. So this folder reads it, and never creates or deletes it.
data "aws_iam_openid_connect_provider" "github" {
  arn = "arn:aws:iam::${local.account_id}:oidc-provider/token.actions.githubusercontent.com"

  lifecycle {
    # We don't manage it, so every plan checks the one setting we rely on.
    postcondition {
      condition     = contains(self.client_id_list, "sts.amazonaws.com")
      error_message = "The GitHub OIDC provider must accept the audience sts.amazonaws.com."
    }
  }
}

# The trust policy: who may take each role. Only a token from GitHub's issuer,
# made for AWS, whose subject is exactly the expected one.
data "aws_iam_policy_document" "pipeline_trust" {
  for_each = local.pipeline_roles

  statement {
    actions = ["sts:AssumeRoleWithWebIdentity"]

    principals {
      type        = "Federated"
      identifiers = [data.aws_iam_openid_connect_provider.github.arn]
    }

    # The audience: the token was made for AWS STS.
    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:aud"
      values   = ["sts.amazonaws.com"]
    }

    # The subject: this repository and this kind of job. StringEquals, with no
    # wildcards: a pattern such as "repo:...:*" would let every branch and every
    # pull request take the role. Several values mean "any one of these".
    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:sub"
      values   = each.value.subjects
    }

    # The branch, for the publish and deploy roles: main only. The GitHub
    # environments have the same rule (infra/github), but there it is a setting
    # one click away. This check holds even if someone loosens the GitHub side.
    dynamic "condition" {
      for_each = each.value.ref == null ? [] : [each.value.ref]

      content {
        test     = "StringEquals"
        variable = "token.actions.githubusercontent.com:ref"
        values   = [condition.value]
      }
    }
  }
}

resource "aws_iam_role" "pipeline" {
  for_each = local.pipeline_roles

  name               = "${local.project}-${each.key}"
  description        = each.value.description
  assume_role_policy = data.aws_iam_policy_document.pipeline_trust[each.key].json

  # The credentials stop working after 1 hour (the default). Our longest apply,
  # a new CloudFront distribution, takes a few minutes.
  max_session_duration = 3600
}
