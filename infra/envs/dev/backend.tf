# dev's own state: the shared state bucket, under its own key.
terraform {
  backend "s3" {
    bucket = "frontend-devops-tfstate-175342148773-ap-south-1-an"
    key    = "envs/dev/terraform.tfstate"
    region = "ap-south-1"

    encrypt             = true
    use_lockfile        = true
    allowed_account_ids = ["175342148773"]
  }
}
