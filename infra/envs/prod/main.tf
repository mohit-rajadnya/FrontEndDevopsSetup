# prod runs the shared site module. Only the inputs differ from dev.
# prod is applied by the pipeline (stage 8), never from a laptop.
module "site" {
  source = "../../modules/static-site"

  project              = local.project
  environment          = local.environment
  protect_from_destroy = true # the default, written out so a reviewer sees it
  zone_name            = local.zone_name
  domain_name          = local.domain_name
}
