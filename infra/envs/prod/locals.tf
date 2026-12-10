# Fixed facts about this environment.
locals {
  project     = "frontend-devops"
  environment = "prod"
  region      = "ap-south-1"    # Mumbai (D-003)
  account_id  = "175342148773"  # public on purpose (D-021)
  zone_name   = "163259874.xyz" # the zone in infra/dns (D-026)
  domain_name = "163259874.xyz" # prod lives on the apex (D-027)
}
