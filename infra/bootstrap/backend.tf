# Where this folder's state lives: in the bucket this folder created.
# A backend block can't use locals or variables (Terraform reads it before
# anything else), so every value is written out in full.
terraform {
  backend "s3" {
    bucket = "frontend-devops-tfstate-175342148773-ap-south-1-an"
    key    = "bootstrap/terraform.tfstate" # one key per folder, so one state each
    region = "ap-south-1"

    encrypt             = true             # S3 encrypts the state and lock files
    use_lockfile        = true             # a .tflock file next to the state: one run at a time
    allowed_account_ids = ["175342148773"] # the same guard as the provider
  }
}
