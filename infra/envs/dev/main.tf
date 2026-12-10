# dev runs the shared site module. Only the inputs differ from prod.
module "site" {
  source = "../../modules/static-site"

  project              = local.project
  environment          = local.environment
  protect_from_destroy = false # dev can be torn down and rebuilt (stage 13)
  zone_name            = local.zone_name
  domain_name          = local.domain_name
}
