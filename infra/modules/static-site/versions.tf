# A module states the oldest versions it works with. The folders that use it
# (infra/envs/dev and infra/envs/prod) pin exact versions and keep the lock file.
terraform {
  required_version = ">= 1.17.2"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 6.74.0, < 7.0.0"
    }
  }
}
