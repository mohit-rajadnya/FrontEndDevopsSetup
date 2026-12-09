# Fixed facts about this folder.
locals {
  project    = "frontend-devops"
  region     = "ap-south-1"    # Route 53 is global; the provider still needs a home region
  account_id = "175342148773"  # public on purpose (D-021)
  domain     = "163259874.xyz" # bought at Namecheap (D-025)
}
