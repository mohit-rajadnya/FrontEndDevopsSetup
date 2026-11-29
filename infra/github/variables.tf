variable "required_approvals" {
  description = "Approvals a pull request needs before it can merge into main."
  type        = number

  # 0 while one person works alone: GitHub never counts the author's own approval.
  # A team would raise it to 1 or 2 and add a CODEOWNERS file.
  default = 0
}
