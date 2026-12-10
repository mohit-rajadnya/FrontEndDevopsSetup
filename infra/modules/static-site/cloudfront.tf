# CloudFront in front of the private bucket: HTTPS, caching and security headers.
# The function, origin access control and policies can't carry tags; the distribution can.

# How CloudFront signs its requests to S3. The bucket policy (bucket_policy.tf)
# lets in only this distribution.
resource "aws_cloudfront_origin_access_control" "site" {
  name                              = "${var.project}-site-${var.environment}"
  description                       = "CloudFront reads the ${var.environment} site bucket"
  origin_access_control_origin_type = "s3"
  signing_behavior                  = "always"
  signing_protocol                  = "sigv4"
}

# Page routes such as /form are not files: this sends them to index.html.
resource "aws_cloudfront_function" "page_route" {
  name    = "${var.project}-page-route-${var.environment}"
  comment = "Rewrite page routes to /index.html"
  runtime = "cloudfront-js-2.0"
  code    = file("${path.module}/functions/page-route.js")
  publish = true
}

# Security headers on every response. CloudFront adds them; no code runs.
resource "aws_cloudfront_response_headers_policy" "security" {
  name    = "${var.project}-security-headers-${var.environment}"
  comment = "HSTS, nosniff, frame options, referrer policy, CSP"

  security_headers_config {
    strict_transport_security {
      access_control_max_age_sec = 31536000 # browsers use only HTTPS for a year
      include_subdomains         = true
      preload                    = false # preloading is a promise that is hard to take back
      override                   = true
    }

    content_type_options {
      override = true # nosniff: the browser trusts the Content-Type and never guesses
    }

    frame_options {
      frame_option = "DENY" # no other site may show this one inside a frame
      override     = true
    }

    referrer_policy {
      referrer_policy = "strict-origin-when-cross-origin"
      override        = true
    }

    content_security_policy {
      # Only the site's own files may load. The build has no inline scripts or styles.
      content_security_policy = "default-src 'self'; object-src 'none'; base-uri 'self'; form-action 'self'; frame-ancestors 'none'"
      override                = true
    }
  }
}

# AWS-managed cache policies. Neither sends cookies, query strings or headers to S3.
data "aws_cloudfront_cache_policy" "optimized" {
  name = "Managed-CachingOptimized" # follows each file's Cache-Control, up to a year
}

data "aws_cloudfront_cache_policy" "disabled" {
  name = "Managed-CachingDisabled" # every request goes to S3
}

resource "aws_cloudfront_distribution" "site" {
  comment             = "${var.project} ${var.environment}"
  aliases             = [var.domain_name] # our name, next to CloudFront's own *.cloudfront.net name
  enabled             = true
  is_ipv6_enabled     = true
  http_version        = "http2and3"
  default_root_object = "index.html"

  # Includes the edge locations in India. Inside the free allowance it costs the same
  # as the cheapest class (100), which has no edge location in India.
  price_class = "PriceClass_200"

  origin {
    origin_id                = "site-bucket"
    domain_name              = local.bucket.domain # the S3 REST endpoint, never the website endpoint
    origin_access_control_id = aws_cloudfront_origin_access_control.site.id
  }

  # Everything not under /assets/: index.html, config.json, build-info.json and
  # the page routes. Never cached, so a new release shows at once.
  default_cache_behavior {
    target_origin_id           = "site-bucket"
    viewer_protocol_policy     = "redirect-to-https"
    allowed_methods            = ["GET", "HEAD"]
    cached_methods             = ["GET", "HEAD"]
    compress                   = true
    cache_policy_id            = data.aws_cloudfront_cache_policy.disabled.id
    response_headers_policy_id = aws_cloudfront_response_headers_policy.security.id

    function_association {
      event_type   = "viewer-request"
      function_arn = aws_cloudfront_function.page_route.arn
    }
  }

  # The build's hashed files. A new build gets new file names, so these can be cached for a year.
  ordered_cache_behavior {
    path_pattern               = "/assets/*"
    target_origin_id           = "site-bucket"
    viewer_protocol_policy     = "redirect-to-https"
    allowed_methods            = ["GET", "HEAD"]
    cached_methods             = ["GET", "HEAD"]
    compress                   = true
    cache_policy_id            = data.aws_cloudfront_cache_policy.optimized.id
    response_headers_policy_id = aws_cloudfront_response_headers_policy.security.id
  }

  restrictions {
    geo_restriction {
      restriction_type = "none"
    }
  }

  # Our own certificate (domain.tf). Only with it does the TLS minimum apply.
  # sni-only is free; "vip" (dedicated IPs) costs extra every month.
  # TLSv1.2_2021: TLS 1.2 and 1.3 only, with modern ciphers.
  viewer_certificate {
    acm_certificate_arn      = aws_acm_certificate_validation.site.certificate_arn # waits until issued
    ssl_support_method       = "sni-only"
    minimum_protocol_version = "TLSv1.2_2021"
  }
}
