variable "region" {
  description = "AWS region to deploy into."
  type        = string
  default     = "ap-southeast-2"
}

variable "project" {
  description = "Prefix for resource names. Must match the IAM policy (aws-devops-lab-*)."
  type        = string
  default     = "aws-devops-lab"
}

variable "environment" {
  description = "Environment tag."
  type        = string
  default     = "lab"
}

variable "alert_email" {
  description = "Email address that receives alarm notifications."
  type        = string

  validation {
    condition     = can(regex("^[^@ ]+@[^@ ]+\\.[^@ ]+$", var.alert_email))
    error_message = "alert_email must look like an email address."
  }
}
