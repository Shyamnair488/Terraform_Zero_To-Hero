variable "region" {
  description = "AWS region"
  type        = string
  default     = "us-east-1"
}

variable "instance_type" {
  description = "EC2 size (t3.small is enough for the labs)"
  type        = string
  default     = "t3.small"
}

variable "key_name" {
  description = "Existing EC2 key pair for SSH. Leave null to use Session Manager only."
  type        = string
  default     = null
}

variable "ssh_cidr" {
  description = "Your public IP in CIDR form, e.g. 203.0.113.7/32. null = no SSH rule."
  type        = string
  default     = null
}

variable "workstation_policy_arn" {
  description = <<-EOT
    IAM policy attached to the workstation role. The labs create IAM roles (EKS project) so
    AdministratorAccess is the simplest - use it ONLY in a throw-away sandbox account.
    PowerUserAccess is enough for the EC2/S3/VPC labs.
  EOT
  type        = string
  default     = "arn:aws:iam::aws:policy/AdministratorAccess"
}
