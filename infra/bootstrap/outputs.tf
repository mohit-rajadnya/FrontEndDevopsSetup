# Printed after apply; scripts read them with `terraform output -raw <name>`.
output "state_bucket" {
  description = "Holds the Terraform state of every folder"
  value       = aws_s3_bucket.this["tfstate"].bucket
}

output "artifact_bucket" {
  description = "Holds builds/ and releases/ (stage 9)"
  value       = aws_s3_bucket.this["artifacts"].bucket
}
