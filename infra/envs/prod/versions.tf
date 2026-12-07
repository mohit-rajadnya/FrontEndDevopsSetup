# Which Terraform and which provider this folder needs. The same exact pins
# as dev: prod runs nothing that dev hasn't run first.
terraform {
  required_version = "1.17.2"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "6.74.0"
    }
  }
}
