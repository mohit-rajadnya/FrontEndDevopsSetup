# Where this folder's state lives: the shared state bucket (infra/bootstrap),
# under its own key. Reading this state needs an AWS login as well as gh's.
terraform {
  backend "s3" {
    bucket = "frontend-devops-tfstate-175342148773-ap-south-1-an"
    key    = "github/terraform.tfstate"
    region = "ap-south-1"

    encrypt             = true
    use_lockfile        = true
    allowed_account_ids = ["175342148773"]
  }
}
