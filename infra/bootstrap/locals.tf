# Fixed facts about this stack. Named once here, used everywhere else.
locals {
  project    = "frontend-devops"
  region     = "ap-south-1"   # Mumbai (D-003)
  account_id = "175342148773" # Public on purpose (D-021); AWS says it is not a secret
}
