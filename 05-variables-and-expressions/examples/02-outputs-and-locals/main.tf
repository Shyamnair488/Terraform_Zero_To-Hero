terraform {
  required_version = ">= 1.9.0"
  required_providers {
    random = {
      source  = "hashicorp/random"
      version = "~> 3.6"
    }
  }
}

variable "project" {
  type    = string
  default = "shop"
}

variable "env" {
  type    = string
  default = "dev"
}

# LOCALS: compute once, reuse everywhere (like a variable you can't set from outside)
locals {
  name_prefix = "${var.project}-${var.env}"
  common_tags = {
    Project     = var.project
    Environment = var.env
    ManagedBy   = "Terraform"
  }
  # locals can reference other locals and resources
  bucket_name = "${local.name_prefix}-${random_id.suffix.hex}"
  is_prod     = var.env == "prod"
}

resource "random_id" "suffix" {
  byte_length = 2
}

output "bucket_name" {
  description = "Plain output"
  value       = local.bucket_name
}

output "tags" {
  description = "Map output"
  value       = merge(local.common_tags, { Name = local.bucket_name })
}

output "is_prod" {
  description = "Conditional output"
  value       = local.is_prod ? "PRODUCTION - be careful" : "non-prod"
}
