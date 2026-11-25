variable "region" {
  type    = string
  default = "us-east-1"
}

variable "ssh_cidr" {
  description = "CIDR allowed to SSH. null = auto-detect YOUR current public IP."
  type        = string
  default     = null
}
