output "site_bucket" {
  description = "Where the dev site's files go."
  value       = module.site.bucket_name
}

output "site_url" {
  description = "The dev site."
  value       = "https://${module.site.distribution_domain}"
}

output "distribution_id" {
  description = "For clearing the cache after a deploy (stage 10)."
  value       = module.site.distribution_id
}
