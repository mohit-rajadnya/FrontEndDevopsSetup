# Which Terraform and which provider this folder needs. Exact pins, the same as
# every other folder, so the same lock file works here.
terraform {
  required_version = "1.17.2"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "6.74.0"
    }
  }
}
