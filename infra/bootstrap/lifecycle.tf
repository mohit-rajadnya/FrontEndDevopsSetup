# Rules S3 runs by itself, about once a day, to delete what is no longer needed.
# They cap the storage bill. None of them touches current state or a release.

resource "aws_s3_bucket_lifecycle_configuration" "tfstate" {
  bucket = aws_s3_bucket.this["tfstate"].id

  rule {
    id     = "old-versions-and-cleanup"
    status = "Enabled"
    filter {} # the whole bucket

    # Old state versions: keep 90 days of history, and never fewer than the 10 newest.
    noncurrent_version_expiration {
      noncurrent_days           = 90
      newer_noncurrent_versions = 10
    }

    # Remove delete markers that have nothing left behind them.
    expiration {
      expired_object_delete_marker = true
    }

    abort_incomplete_multipart_upload {
      days_after_initiation = 7
    }
  }

  # Rules about old versions need versioning on first (the provider docs do the same).
  depends_on = [aws_s3_bucket_versioning.this]
}

resource "aws_s3_bucket_lifecycle_configuration" "artifacts" {
  bucket = aws_s3_bucket.this["artifacts"].id

  # Builds from merges to main serve dev only: gone after 30 days.
  # releases/ has no rule on purpose: every release is kept for rollback.
  rule {
    id     = "expire-builds"
    status = "Enabled"
    filter {
      prefix = "builds/"
    }

    expiration {
      days = 30
    }

    noncurrent_version_expiration {
      noncurrent_days = 7 # a week to undo an accidental delete
    }
  }

  rule {
    id     = "cleanup"
    status = "Enabled"
    filter {} # the whole bucket

    expiration {
      expired_object_delete_marker = true
    }

    abort_incomplete_multipart_upload {
      days_after_initiation = 7
    }
  }

  depends_on = [aws_s3_bucket_versioning.this]
}
