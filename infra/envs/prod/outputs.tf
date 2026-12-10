output "site_bucket" {
  description = "Where the prod site's files go."
  value       = module.site.bucket_name
}

output "site_url" {
  description = "The prod site."
  value       = "https://${local.domain_name}"
}

output "cloudfront_url" {
  description = "The same site by CloudFront's own name. If this works and site_url doesn't, look at DNS."
  value       = "https://${module.site.distribution_domain}"
}

output "distribution_id" {
  description = "For clearing the cache after a deploy (stage 10)."
  value       = module.site.distribution_id
}
