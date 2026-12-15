# Stage 11: where the alarm emails go. The address is personal and this
# repository is public, so it never goes into git. Terraform makes the
# parameter with a placeholder; you set the real address once, with the CLI:
#
#   aws ssm put-parameter --region ap-south-1 --name /frontend-devops/alarm-email --overwrite --value "<your address>"
#
# infra/envs/dev and infra/envs/prod read it when they plan. Terraform marks
# the value as sensitive, so plans and logs show "(sensitive value)".
resource "aws_ssm_parameter" "alarm_email" {
  name        = "/${local.project}/alarm-email"
  description = "Email address for CloudWatch alarms (stage 11). Set with the CLI, never in git."
  type        = "String" # not a secret, only private: no KMS key needed
  value       = "set-me"

  lifecycle {
    ignore_changes = [value] # the address you set by hand stays
  }
}
