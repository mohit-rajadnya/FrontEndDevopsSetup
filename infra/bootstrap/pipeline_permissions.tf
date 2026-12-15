# Stage 7: what each pipeline role may do once GitHub has logged it in.
# Stages 9 to 13 add the artifacts, logs, alarms and firewall statements.
# No role gets any IAM permission, so no role can widen its own access.

locals {
  # The environments the pipeline deploys. The names follow infra/envs/<env>
  # and modules/static-site: change them together.
  pipeline_environments = {
    # dev may deploy any build of main, and releases.
    dev = { domain = "dev.163259874.xyz", other = "prod", artifact_prefixes = ["builds", "releases"] }
    # prod deploys releases only: a version that was tested on dev first.
    prod = { domain = "163259874.xyz", other = "dev", artifact_prefixes = ["releases"] }
  }

  state_bucket_arn    = aws_s3_bucket.this["tfstate"].arn
  artifact_bucket_arn = aws_s3_bucket.this["artifacts"].arn

  # The same name rules as modules/static-site (bucket.tf and logging.tf).
  site_bucket_arns = {
    for env in keys(local.pipeline_environments) :
    env => "arn:aws:s3:::${local.project}-site-${env}-${local.account_id}-${local.region}-an"
  }
  log_bucket_arns = {
    for env in keys(local.pipeline_environments) :
    env => "arn:aws:s3:::${local.project}-logs-${env}-${local.account_id}-${local.region}-an"
  }

  # CloudFront's certificates, metrics, logs and firewall all live in us-east-1.
  cloudfront_region = "us-east-1"
}

# plan: used by pull requests, so by code that nobody has reviewed yet (a pull
# request can even change the workflow file). So it can only read.
data "aws_iam_policy_document" "plan" {
  # The Terraform state of dev and prod, read only. Pull request plans run with
  # -lock=false (D-029): this role can't write a lock file, so it can never
  # block an apply or break an apply's lock.
  statement {
    sid       = "StateList"
    actions   = ["s3:ListBucket"]
    resources = [local.state_bucket_arn]
  }

  statement {
    sid       = "StateRead"
    actions   = ["s3:GetObject"]
    resources = [for env in keys(local.pipeline_environments) : "${local.state_bucket_arn}/envs/${env}/terraform.tfstate"]
  }

  # The plan's refresh: read the live settings of what the site module manages.
  # Bucket settings only, not the files inside the buckets.
  statement {
    sid       = "BucketSettingsRead"
    actions   = ["s3:Get*", "s3:List*"]
    resources = concat(values(local.site_bucket_arns), values(local.log_bucket_arns))
  }

  statement {
    sid = "CdnCertificatesDnsRead"
    actions = [
      "cloudfront:Describe*", "cloudfront:Get*", "cloudfront:List*",
      "acm:Describe*", "acm:Get*", "acm:List*",
      "route53:Get*", "route53:List*",
    ]
    resources = ["*"]
  }

  # Stage 11: the alarms, their topic, the log delivery and the firewall.
  statement {
    sid = "MonitoringRead"
    actions = [
      "cloudwatch:Describe*", "cloudwatch:List*",
      "sns:Get*", "sns:List*",
      "logs:GetDelivery*", "logs:DescribeDeliver*", "logs:ListTagsForResource",
      "wafv2:Get*", "wafv2:List*",
    ]
    resources = ["*"]
  }

  # The env folders read the alarm address from here (alarm_email.tf).
  statement {
    sid       = "AlarmEmailRead"
    actions   = ["ssm:GetParameter"]
    resources = [aws_ssm_parameter.alarm_email.arn]
  }
}

# publish: the build job on main (stage 9). It can add an artifact, never
# read, change or delete one. The bucket policy (buckets.tf) also refuses any
# upload to releases/ that could overwrite: a version is written once.
data "aws_iam_policy_document" "publish" {
  statement {
    sid     = "ArtifactsWrite"
    actions = ["s3:PutObject"]
    resources = [
      "${local.artifact_bucket_arn}/builds/*",
      "${local.artifact_bucket_arn}/releases/*",
    ]
  }
}

# deploy-dev and deploy-prod: used by jobs in the dev or prod environment,
# which GitHub runs only from main (and, for prod, after your approval).
# Each can run terraform apply for its own environment, and deploy the site.
data "aws_iam_policy_document" "deploy" {
  for_each = local.pipeline_environments

  # Its own state file and lock file. Nothing else in the state bucket.
  statement {
    sid       = "StateList"
    actions   = ["s3:ListBucket"]
    resources = [local.state_bucket_arn]
  }

  statement {
    sid       = "StateReadWrite"
    actions   = ["s3:GetObject", "s3:PutObject"]
    resources = ["${local.state_bucket_arn}/envs/${each.key}/terraform.tfstate"]
  }

  statement {
    sid       = "StateLock"
    actions   = ["s3:GetObject", "s3:PutObject", "s3:DeleteObject"]
    resources = ["${local.state_bucket_arn}/envs/${each.key}/terraform.tfstate.tflock"]
  }

  # Its own site bucket and log bucket: create, configure, fill, empty, delete.
  statement {
    sid     = "SiteAndLogBuckets"
    actions = ["s3:*"]
    resources = [
      local.site_bucket_arns[each.key], "${local.site_bucket_arns[each.key]}/*",
      local.log_bucket_arns[each.key], "${local.log_bucket_arns[each.key]}/*",
    ]
  }

  # Stage 10: read the artifact it deploys. Only the prefixes its environment
  # may deploy, so prod can't be given a build that never became a release.
  statement {
    sid       = "ArtifactsList"
    actions   = ["s3:ListBucket"] # without it, a missing artifact reads as 403, not 404
    resources = [local.artifact_bucket_arn]
  }

  statement {
    sid       = "ArtifactsRead"
    actions   = ["s3:GetObject"]
    resources = [for prefix in each.value.artifact_prefixes : "${local.artifact_bucket_arn}/${prefix}/*"]
  }

  # CloudFront and certificates get random IDs, so they can't be named here in
  # advance. The last statement keeps each role off the other environment's.
  statement {
    sid       = "CloudFront"
    actions   = ["cloudfront:*"]
    resources = ["*"]
  }

  statement {
    sid       = "CertificatesInUsEast1"
    actions   = ["acm:*"]
    resources = ["*"]

    condition {
      test     = "StringEquals"
      variable = "aws:RequestedRegion"
      values   = [local.cloudfront_region] # CloudFront only uses certificates from there
    }
  }

  statement {
    sid       = "DnsRead"
    actions   = ["route53:Get*", "route53:List*"]
    resources = ["*"]
  }

  # DNS changes: only this environment's own records. The zone is shared
  # (infra/dns), so this is the line between dev and prod inside it.
  statement {
    sid       = "DnsOwnRecords"
    actions   = ["route53:ChangeResourceRecordSets"]
    resources = ["arn:aws:route53:::hostedzone/*"] # the names below pin it to our domain

    # Every record in the change is the site's name, or an ACM validation
    # record under it ("_" and a hash) ...
    condition {
      test     = "ForAllValues:StringLike"
      variable = "route53:ChangeResourceRecordSetsNormalizedRecordNames"
      values   = [each.value.domain, "_*.${each.value.domain}"]
    }

    # ... of a type the site uses. Never NS or SOA, which hold the zone together.
    condition {
      test     = "ForAllValues:StringEquals"
      variable = "route53:ChangeResourceRecordSetsRecordTypes"
      values   = ["A", "AAAA", "CNAME"]
    }

    # ForAllValues also passes when a key is missing, so require both keys.
    condition {
      test     = "Null"
      variable = "route53:ChangeResourceRecordSetsNormalizedRecordNames"
      values   = ["false"]
    }

    condition {
      test     = "Null"
      variable = "route53:ChangeResourceRecordSetsRecordTypes"
      values   = ["false"]
    }
  }

  # Stage 11: the alarms and their topic, named after this environment.
  statement {
    sid = "Alarms"
    actions = [
      "cloudwatch:PutMetricAlarm", "cloudwatch:DeleteAlarms",
      "cloudwatch:TagResource", "cloudwatch:UntagResource", "cloudwatch:ListTagsForResource",
    ]
    resources = ["arn:aws:cloudwatch:${local.cloudfront_region}:${local.account_id}:alarm:${local.project}-${each.key}-*"]
  }

  statement {
    sid       = "AlarmsRead"
    actions   = ["cloudwatch:DescribeAlarms"]
    resources = ["*"]
  }

  statement {
    sid       = "AlarmTopic"
    actions   = ["sns:*"]
    resources = ["arn:aws:sns:${local.cloudfront_region}:${local.account_id}:${local.project}-${each.key}-*"] # the topic and its subscriptions
  }

  # Stage 11: CloudFront's access logs. The delivery source and destination
  # carry this environment's name; a delivery gets a random ID.
  statement {
    sid = "LogDelivery"
    actions = [
      "logs:PutDeliverySource", "logs:GetDeliverySource", "logs:DeleteDeliverySource",
      "logs:PutDeliveryDestination", "logs:GetDeliveryDestination", "logs:DeleteDeliveryDestination",
      "logs:PutDeliveryDestinationPolicy", "logs:GetDeliveryDestinationPolicy", "logs:DeleteDeliveryDestinationPolicy",
      "logs:CreateDelivery", "logs:GetDelivery", "logs:DeleteDelivery", "logs:UpdateDeliveryConfiguration",
      "logs:TagResource", "logs:UntagResource", "logs:ListTagsForResource",
    ]
    resources = [
      "arn:aws:logs:${local.cloudfront_region}:${local.account_id}:delivery-source:${local.project}-${each.key}-*",
      "arn:aws:logs:${local.cloudfront_region}:${local.account_id}:delivery-destination:${local.project}-${each.key}-*",
      "arn:aws:logs:${local.cloudfront_region}:${local.account_id}:delivery:*",
    ]
  }

  statement {
    sid       = "LogDeliveryRead"
    actions   = ["logs:DescribeDeliveries", "logs:DescribeDeliverySources", "logs:DescribeDeliveryDestinations"]
    resources = ["*"]
  }

  # Stage 11: the firewall (off unless waf_enabled). CloudFront's web ACLs
  # live in us-east-1 and get random IDs, like distributions.
  statement {
    sid       = "FirewallInUsEast1"
    actions   = ["wafv2:*"]
    resources = ["*"]

    condition {
      test     = "StringEquals"
      variable = "aws:RequestedRegion"
      values   = [local.cloudfront_region]
    }
  }

  statement {
    sid       = "AlarmEmailRead"
    actions   = ["ssm:GetParameter"]
    resources = [aws_ssm_parameter.alarm_email.arn]
  }

  # Stage 13: after a teardown, search both regions for anything still tagged.
  statement {
    sid       = "TeardownCheck"
    actions   = ["tag:GetResources"]
    resources = ["*"]
  }

  # Seat belt: never touch anything tagged with the other environment, whatever
  # the statements above allow (a Deny always beats an Allow). AWS reads this
  # tag on distributions, certificates, alarms, topics, web ACLs and deliveries.
  statement {
    sid       = "NotTheOtherEnvironment"
    effect    = "Deny"
    actions   = ["*"]
    resources = ["*"]

    condition {
      test     = "StringEquals"
      variable = "aws:ResourceTag/environment"
      values   = [each.value.other]
    }
  }
}

locals {
  pipeline_policies = {
    plan        = data.aws_iam_policy_document.plan.json
    publish     = data.aws_iam_policy_document.publish.json
    deploy-dev  = data.aws_iam_policy_document.deploy["dev"].json
    deploy-prod = data.aws_iam_policy_document.deploy["prod"].json
  }
}

resource "aws_iam_role_policy" "pipeline" {
  for_each = local.pipeline_policies

  name   = "pipeline-permissions"
  role   = aws_iam_role.pipeline[each.key].id
  policy = each.value
}

# Only the policy above, nothing added by hand. If someone attaches, say,
# AdministratorAccess to a pipeline role in the console, the next plan shows
# it and the apply removes it.
resource "aws_iam_role_policies_exclusive" "pipeline" {
  for_each = aws_iam_role.pipeline

  role_name    = each.value.name
  policy_names = [aws_iam_role_policy.pipeline[each.key].name]
}

resource "aws_iam_role_policy_attachments_exclusive" "pipeline" {
  for_each = aws_iam_role.pipeline

  role_name   = each.value.name
  policy_arns = [] # no managed policies at all
}
