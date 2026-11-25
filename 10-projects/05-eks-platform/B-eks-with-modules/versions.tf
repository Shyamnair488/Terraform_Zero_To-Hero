terraform {
  required_version = ">= 1.9.0"
  required_providers {
    aws = {
      source = "hashicorp/aws"
      # Your original pinned "< 6.0" because it used EKS module v20. Module v21+ supports AWS provider v6.
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region = var.region

  default_tags {
    tags = {
      Project   = "eks-with-modules"
      ManagedBy = "Terraform"
    }
  }
}
