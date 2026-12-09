output "name_servers" {
  description = "Copy these 4 into Namecheap: Domain List > Manage > Nameservers > Custom DNS."
  value       = aws_route53_zone.main.name_servers
}

output "zone_id" {
  description = "For CLI commands such as aws route53 list-resource-record-sets."
  value       = aws_route53_zone.main.zone_id
}
