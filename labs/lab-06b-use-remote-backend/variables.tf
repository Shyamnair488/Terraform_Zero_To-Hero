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
  description = "List of instance types. NOTE: your original default was [\"t3.micro,t3.small\"] - ONE string with a comma, which is not a valid type!"
  type        = list(string)
  default     = ["t3.micro", "t3.small"]
}

variable "env" {
  type    = string
  default = "Dev"
}
