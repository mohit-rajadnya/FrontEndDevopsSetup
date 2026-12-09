# The public DNS zone for the whole domain. Namecheap (the registrar) hands the
# domain to this zone's 4 name servers. dev and prod add their own records (part 2).
resource "aws_route53_zone" "main" {
  name    = local.domain
  comment = "${local.project}: dev, prod and any later subdomains"

  lifecycle {
    # A new zone gets 4 new name servers. Namecheap would still point at the old
    # ones, so every name under the domain would stop working until someone fixed
    # the registrar by hand and the change spread.
    prevent_destroy = true
  }
}
