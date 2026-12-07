# The private bucket that holds the built site. Only CloudFront reads it (part 2).

data "aws_caller_identity" "current" {}
data "aws_region" "current" {}

locals {
  # Same rule as the bootstrap buckets (D-021): this account's regional namespace.
  bucket_name = "${var.project}-site-${var.environment}-${data.aws_caller_identity.current.account_id}-${data.aws_region.current.region}-an"
}

# prevent_destroy must be a literal value (Terraform 1.17 refuses a variable there).
# So the bucket is written twice, and count keeps exactly one of the two:
# a deletable one for dev, a protected one for prod.
resource "aws_s3_bucket" "site" {
  count = var.protect_from_destroy ? 0 : 1

  bucket           = local.bucket_name
  bucket_namespace = "account-regional"
  force_destroy    = true # a destroy empties the bucket first; the next deploy refills it
}

resource "aws_s3_bucket" "site_protected" {
  count = var.protect_from_destroy ? 1 : 0

  bucket           = local.bucket_name
  bucket_namespace = "account-regional"

  lifecycle {
    prevent_destroy = true
  }
}

locals {
  # Whichever copy exists. Everything below uses these fields. Picking single fields,
  # not the whole resource, avoids warnings about its old, deprecated settings.
  bucket = {
    id     = one(concat(aws_s3_bucket.site[*].id, aws_s3_bucket.site_protected[*].id))
    arn    = one(concat(aws_s3_bucket.site[*].arn, aws_s3_bucket.site_protected[*].arn))
    domain = one(concat(aws_s3_bucket.site[*].bucket_regional_domain_name, aws_s3_bucket.site_protected[*].bucket_regional_domain_name))
  }
}

# Undo a bad upload or delete: the previous version of every file stays for 30 days.
resource "aws_s3_bucket_versioning" "site" {
  bucket = local.bucket.id

  versioning_configuration {
    status = "Enabled"
  }
}

# S3-managed keys: the files are public through CloudFront anyway, so a KMS key
# would add cost and key policies for nothing. SSE-C stays blocked, as in the bootstrap.
resource "aws_s3_bucket_server_side_encryption_configuration" "site" {
  bucket = local.bucket.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
    blocked_encryption_types = ["SSE-C"]
  }
}

# Nobody reaches the bucket directly, so nobody can skip CloudFront's HTTPS and headers.
resource "aws_s3_bucket_public_access_block" "site" {
  bucket = local.bucket.id

  block_public_acls       = true
  ignore_public_acls      = true
  block_public_policy     = true
  restrict_public_buckets = true
}

# ACLs off: the bucket policy alone decides access.
resource "aws_s3_bucket_ownership_controls" "site" {
  bucket = local.bucket.id

  rule {
    object_ownership = "BucketOwnerEnforced"
  }
}

# Old versions go after 30 days, so the bill can't keep growing with every deploy.
resource "aws_s3_bucket_lifecycle_configuration" "site" {
  bucket = local.bucket.id

  rule {
    id     = "old-versions-and-cleanup"
    status = "Enabled"

    filter {} # the whole bucket

    noncurrent_version_expiration {
      noncurrent_days = 30
    }

    expiration {
      expired_object_delete_marker = true
    }

    abort_incomplete_multipart_upload {
      days_after_initiation = 7
    }
  }

  depends_on = [aws_s3_bucket_versioning.site]
}
