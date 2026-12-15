# Printed after apply; scripts read them with `terraform output -raw <name>`.
output "state_bucket" {
  description = "Holds the Terraform state of every folder"
  value       = aws_s3_bucket.this["tfstate"].bucket
}

output "artifact_bucket" {
  description = "Holds builds/ and releases/ (stage 9)"
  value       = aws_s3_bucket.this["artifacts"].bucket
}

output "pipeline_role_arns" {
  description = "The roles GitHub Actions logs in to (stage 7)"
  value       = { for name, role in aws_iam_role.pipeline : name => role.arn }
}

output "alarm_email_parameter" {
  description = "Set your alarm address here with aws ssm put-parameter (stage 11)"
  value       = aws_ssm_parameter.alarm_email.name
}
