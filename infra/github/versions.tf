# Which Terraform and which provider this folder needs.
terraform {
  # Exact pin, like app/.nvmrc: every plan and apply uses the same Terraform.
  required_version = "1.17.2"

  required_providers {
    github = {
      source  = "integrations/github"
      version = "6.13.0"
    }
  }
}
