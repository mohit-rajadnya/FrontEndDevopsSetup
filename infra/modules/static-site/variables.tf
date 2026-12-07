# The module's inputs. dev and prod differ only in these values.

variable "project" {
  description = "Project name: the start of every resource name."
  type        = string
}

variable "environment" {
  description = "Which copy of the site this is: dev or prod."
  type        = string

  validation {
    condition     = contains(["dev", "prod"], var.environment)
    error_message = "The environment must be \"dev\" or \"prod\"."
  }
}

variable "protect_from_destroy" {
  description = "true: Terraform refuses any plan that would delete the site bucket. Only dev sets false."
  type        = bool
  default     = true # the safe value is the default
}
