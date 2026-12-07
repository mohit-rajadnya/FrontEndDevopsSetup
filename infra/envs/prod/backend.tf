# prod's own state: the shared state bucket, under its own key. A mistake in
# dev's state can't touch prod's.
terraform {
  backend "s3" {
    bucket = "frontend-devops-tfstate-175342148773-ap-south-1-an"
    key    = "envs/prod/terraform.tfstate"
    region = "ap-south-1"

    encrypt             = true
    use_lockfile        = true
    allowed_account_ids = ["175342148773"]
  }
}
