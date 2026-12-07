# Who may read the site bucket: only this distribution, and only over HTTPS.
data "aws_iam_policy_document" "site" {
  statement {
    sid    = "CloudFrontReadsThisBucket"
    effect = "Allow"
    actions = [
      "s3:GetObject",  # read the files
      "s3:ListBucket", # lets S3 answer 404 for a missing file, instead of 403
    ]

    principals {
      type        = "Service"
      identifiers = ["cloudfront.amazonaws.com"]
    }

    resources = [
      local.bucket.arn,
      "${local.bucket.arn}/*",
    ]

    condition {
      test     = "StringEquals"
      variable = "AWS:SourceArn"
      values   = [aws_cloudfront_distribution.site.arn] # this distribution, not any CloudFront
    }
  }

  statement {
    sid     = "DenyPlainHttp"
    effect  = "Deny"
    actions = ["s3:*"]

    principals {
      type        = "*"
      identifiers = ["*"]
    }

    resources = [
      local.bucket.arn,
      "${local.bucket.arn}/*",
    ]

    condition {
      test     = "Bool"
      variable = "aws:SecureTransport"
      values   = ["false"]
    }
  }
}

resource "aws_s3_bucket_policy" "site" {
  bucket = local.bucket.id
  policy = data.aws_iam_policy_document.site.json

  # S3 refuses two settings changes on one bucket at the same moment, and the
  # provider doesn't retry this one. So the public access block goes first.
  depends_on = [aws_s3_bucket_public_access_block.site]
}
