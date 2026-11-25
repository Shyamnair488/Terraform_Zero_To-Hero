terraform {
  required_version = ">= 1.9.0"
  required_providers {
    local = {
      source  = "hashicorp/local"
      version = "~> 2.5"
    }
  }
}

variable "env" {
  type    = string
  default = "dev"
  validation {
    condition     = contains(["dev", "staging", "prod"], var.env)
    error_message = "env must be dev, staging or prod."
  }
}

variable "enable_banner" {
  type    = bool
  default = true
}

locals {
  # condition ? value_if_true : value_if_false
  instance_type = var.env == "prod" ? "m5.large" : "t3.micro"
  replicas      = var.env == "prod" ? 3 : (var.env == "staging" ? 2 : 1)
  volume_size   = var.env == "prod" ? 12 : 8 # same pattern used in your Lab 03
}

# count + conditional = optional resource
resource "local_file" "banner" {
  count    = var.enable_banner ? 1 : 0
  filename = "${path.module}/banner.txt"
  content  = "Environment: ${var.env}\n"
}

output "decision" {
  value = {
    instance_type = local.instance_type
    replicas      = local.replicas
    volume_size   = local.volume_size
    banner_file   = one(local_file.banner[*].filename) # null when count = 0
  }
}
