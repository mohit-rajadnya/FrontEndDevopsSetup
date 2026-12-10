# The site's own name: a certificate for it, and DNS records that point it at CloudFront.

# The shared zone from infra/dns, read here, never managed here. Looked up by
# name, so this module doesn't need that folder's state.
data "aws_route53_zone" "main" {
  name         = var.zone_name
  private_zone = false
}

# CloudFront only accepts certificates from us-east-1, wherever the rest lives.
# Provider 6 can send a single resource to another region with this argument.
resource "aws_acm_certificate" "site" {
  region            = "us-east-1"
  domain_name       = var.domain_name
  validation_method = "DNS" # prove we control the name with a DNS record

  lifecycle {
    create_before_destroy = true # a replacement is issued before the old one goes
  }
}

# The record ACM asked for. Keep it forever: ACM renews the certificate by
# itself, but only while it can still find this record.
resource "aws_route53_record" "certificate_validation" {
  for_each = {
    for option in aws_acm_certificate.site.domain_validation_options : option.domain_name => {
      name   = option.resource_record_name
      record = option.resource_record_value
      type   = option.resource_record_type
    }
  }

  zone_id = data.aws_route53_zone.main.zone_id
  name    = each.value.name
  type    = each.value.type
  records = [each.value.record]
  ttl     = 60
}

# Creates nothing in AWS: Terraform waits here (up to 75 minutes) until ACM
# says the certificate is issued. CloudFront refuses a certificate that isn't.
resource "aws_acm_certificate_validation" "site" {
  region                  = "us-east-1"
  certificate_arn         = aws_acm_certificate.site.arn
  validation_record_fqdns = [for record in aws_route53_record.certificate_validation : record.fqdn]
}

# The name points at the distribution. An alias is Route 53's own kind of pointer:
# it works on the apex (a CNAME can't), and queries for it are free.
# AAAA as well as A, because the distribution answers over IPv6 too.
resource "aws_route53_record" "site" {
  for_each = toset(["A", "AAAA"])

  zone_id = data.aws_route53_zone.main.zone_id
  name    = var.domain_name
  type    = each.key

  alias {
    name                   = aws_cloudfront_distribution.site.domain_name
    zone_id                = aws_cloudfront_distribution.site.hosted_zone_id
    evaluate_target_health = false # must be false for CloudFront
  }
}
