# Using a PUBLIC module from the Terraform Registry (your Project 5).
# https://registry.terraform.io/modules/terraform-aws-modules/vpc/aws
terraform {
  required_version = ">= 1.9.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region = var.region
}

data "aws_availability_zones" "available" {
  state = "available"
}

module "vpc" {
  source  = "terraform-aws-modules/vpc/aws"
  version = "~> 6.0" # ALWAYS pin registry modules

  name = "my-vpc"
  cidr = "10.0.0.0/16"

  azs             = slice(data.aws_availability_zones.available.names, 0, 2)
  private_subnets = ["10.0.1.0/24", "10.0.2.0/24"]
  public_subnets  = ["10.0.101.0/24", "10.0.102.0/24"]

  # A NAT gateway costs ~$32/month + data. Off by default here; your original Project 5 had it ON.
  enable_nat_gateway = var.enable_nat_gateway
  single_nat_gateway = true # one shared NAT instead of one per AZ (cheaper)
  enable_vpn_gateway = false

  tags = {
    Terraform   = "true"
    Environment = "dev"
  }
}
