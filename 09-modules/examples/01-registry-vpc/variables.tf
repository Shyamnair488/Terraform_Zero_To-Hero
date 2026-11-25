variable "region" {
  type    = string
  default = "us-east-1"
}

variable "enable_nat_gateway" {
  description = "Create a NAT gateway (COSTS MONEY ~ $0.045/h)"
  type        = bool
  default     = false
}
