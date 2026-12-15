# The two buckets, keyed by their job. Names live in this account's
# regional namespace (D-021): <prefix>-<account>-<region>-an.
locals {
  name_suffix = "${local.account_id}-${local.region}-an"

  buckets = {
    tfstate   = "${local.project}-tfstate-${local.name_suffix}"   # state of every Terraform folder
    artifacts = "${local.project}-artifacts-${local.name_suffix}" # builds and releases (stage 9)
  }
}

# One resource block, two buckets: for_each makes one bucket per map entry.
resource "aws_s3_bucket" "this" {
  for_each = local.buckets

  bucket           = each.value
  bucket_namespace = "account-regional"

  # Neither bucket can be rebuilt: one holds every state, the other every release.
  lifecycle {
    prevent_destroy = true
  }
}

# Keep every old copy: an overwrite or delete leaves the previous version behind,
# so a broken state file or a deleted release can be brought back.
resource "aws_s3_bucket_versioning" "this" {
  for_each = aws_s3_bucket.this

  bucket = each.value.id

  versioning_configuration {
    status = "Enabled"
  }
}

# Encrypt every object at rest with S3-managed keys, and refuse uploads that
# bring their own key (SSE-C). Written out so a manual change shows as drift.
resource "aws_s3_bucket_server_side_encryption_configuration" "this" {
  for_each = aws_s3_bucket.this

  bucket = each.value.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
    blocked_encryption_types = ["SSE-C"]
  }
}

# Nothing in these buckets is ever public. All four flags are written out:
# the provider's default for each one is false, weaker than AWS's own default.
resource "aws_s3_bucket_public_access_block" "this" {
  for_each = aws_s3_bucket.this

  bucket = each.value.id

  block_public_acls       = true # refuse new public ACLs
  ignore_public_acls      = true # ignore any public ACL that exists
  block_public_policy     = true # refuse a bucket policy that grants public access
  restrict_public_buckets = true # if a public policy exists anyway, only this account gets in
}

# ACLs off: the bucket owns every object, so the bucket policy alone decides access.
resource "aws_s3_bucket_ownership_controls" "this" {
  for_each = aws_s3_bucket.this

  bucket = each.value.id

  rule {
    object_ownership = "BucketOwnerEnforced"
  }
}

# The policy text, built from HCL. This data source calls no AWS API: it only
# writes and checks the JSON. A Deny for "*" is not "public" to S3; only Allows are.
data "aws_iam_policy_document" "bucket" {
  for_each = aws_s3_bucket.this

  statement {
    sid     = "DenyPlainHttp"
    effect  = "Deny"
    actions = ["s3:*"]

    principals {
      type        = "*"
      identifiers = ["*"]
    }

    resources = [
      each.value.arn,        # the bucket itself
      "${each.value.arn}/*", # every object in it
    ]

    condition {
      test     = "Bool"
      variable = "aws:SecureTransport"
      values   = ["false"] # i.e. the request came over plain HTTP
    }
  }

  # Stage 9, artifacts bucket only: a release is written once, never replaced.
  # S3 refuses any upload to releases/ that lacks "If-None-Match: *", the
  # header that means "only if this key doesn't exist yet". With it, a second
  # upload of the same version fails with 412 Precondition Failed.
  # This binds every caller, admins included.
  dynamic "statement" {
    for_each = each.key == "artifacts" ? [each.value.arn] : []

    content {
      sid       = "ReleasesAreWriteOnce"
      effect    = "Deny"
      actions   = ["s3:PutObject"]
      resources = ["${statement.value}/releases/*"]

      principals {
        type        = "*"
        identifiers = ["*"]
      }

      # The header is missing ...
      condition {
        test     = "Null"
        variable = "s3:if-none-match"
        values   = ["true"]
      }

      # ... on a request that creates the object (PutObject, or the end of a
      # multipart upload). The multipart steps before it can't carry the header.
      condition {
        test     = "Bool"
        variable = "s3:ObjectCreationOperation"
        values   = ["true"]
      }
    }
  }
}

# Attach it.
resource "aws_s3_bucket_policy" "this" {
  for_each = aws_s3_bucket.this

  bucket = each.value.id
  policy = data.aws_iam_policy_document.bucket[each.key].json

  # S3 rejects two settings changes on one bucket at the same moment, and the
  # provider doesn't retry that here. So the public access block goes first.
  depends_on = [aws_s3_bucket_public_access_block.this]
}
