# The same account guard and tags as infra/bootstrap, with environment = prod.
provider "aws" {
  region              = local.region
  allowed_account_ids = [local.account_id]

  default_tags {
    tags = {
      project     = local.project
      environment = local.environment
      managed-by  = "terraform"
    }
  }
}
