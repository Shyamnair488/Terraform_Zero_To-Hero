variable "enable_nat_gateway" {
  description = "Create a NAT gateway (~$0.045/h + data processing)"
  type        = bool
  default     = false
}

variable "enable_vpn_gateway" {
  description = "Create a VPN gateway (hourly charge only once attached/used)"
  type        = bool
  default     = false
}
