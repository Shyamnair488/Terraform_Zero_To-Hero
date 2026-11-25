# "Network team" config: creates values other teams need.
terraform {
  required_version = ">= 1.9.0"
  required_providers {
    random = {
      source  = "hashicorp/random"
      version = "~> 3.6"
    }
  }
}

resource "random_id" "vpc" {
  byte_length = 3
}

output "vpc_id" {
  value = "vpc-${random_id.vpc.hex}"
}

output "subnet_cidrs" {
  value = ["10.0.1.0/24", "10.0.2.0/24"]
}
