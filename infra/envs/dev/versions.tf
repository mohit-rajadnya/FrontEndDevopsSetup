# Which Terraform and which provider this folder needs. Exact pins, like
# infra/bootstrap: every plan and apply uses the same versions.
terraform {
  required_version = "1.17.2"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "6.74.0"
    }
  }
}
