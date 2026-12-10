output "bucket_name" {
  description = "The site bucket. The deploy job (stage 10) uploads here."
  value       = local.bucket.id # for an S3 bucket, the ID is its name
}

output "distribution_id" {
  description = "Needed to clear CloudFront's cache after a deploy (stage 10)."
  value       = aws_cloudfront_distribution.site.id
}

output "distribution_domain" {
  description = "CloudFront's own name for the distribution. It keeps working next to our name."
  value       = aws_cloudfront_distribution.site.domain_name
}
