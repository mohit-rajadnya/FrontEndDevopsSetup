# The zone's own state, under its own key. Destroying dev or prod can never
# touch it, because their states don't contain it.
terraform {
  backend "s3" {
    bucket = "frontend-devops-tfstate-175342148773-ap-south-1-an"
    key    = "dns/terraform.tfstate"
    region = "ap-south-1"

    encrypt             = true
    use_lockfile        = true
    allowed_account_ids = ["175342148773"]
  }
}
