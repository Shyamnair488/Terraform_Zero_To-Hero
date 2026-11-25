variable "aws_ami" {
  description = "AMI to use. null = latest Amazon Linux 2023 (recommended). Your original hard-coded ami-0add9dc62cfab3c11 only exists in some regions."
  type        = string
  default     = null
}

variable "ssh_cidr" {
  description = "CIDR allowed to SSH. 0.0.0.0/0 is fine for a short lab, NOT for real use."
  type        = string
  default     = "0.0.0.0/0"
}

variable "aws_instance_type" {
  type    = string
  default = "t3.small"
}

variable "instance_count" {
  type    = number
  default = 1
}

variable "env" {
  description = "Environment: Dev, Staging or Prod"
  type        = string
  default     = "Dev"

  validation {
    condition     = contains(["Dev", "Staging", "Prod"], var.env)
    error_message = "env must be Dev, Staging or Prod (case-sensitive)."
  }
}
