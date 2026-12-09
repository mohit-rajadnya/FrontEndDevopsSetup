# The same account guard and tags as infra/bootstrap. environment = shared:
# the zone serves dev and prod, so a dev teardown search never matches it.
provider "aws" {
  region              = local.region
  allowed_account_ids = [local.account_id]

  default_tags {
    tags = {
      project     = local.project
      environment = "shared"
      managed-by  = "terraform"
    }
  }
}
