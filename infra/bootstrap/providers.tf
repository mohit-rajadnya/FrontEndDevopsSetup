# How Terraform talks to AWS. Credentials come from `aws login` on the laptop;
# nothing secret is stored in this folder.
provider "aws" {
  region = local.region

  # Stop before touching anything if the laptop is signed in to another account.
  allowed_account_ids = [local.account_id]

  # Put on every resource this folder creates (cost reports, teardown search).
  default_tags {
    tags = {
      project     = local.project
      environment = "shared" # serves dev and prod, so a dev teardown never matches it
      managed-by  = "terraform"
    }
  }
}
