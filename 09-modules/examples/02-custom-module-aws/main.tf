# Calls OUR module once per environment with for_each (a module can use count/for_each too).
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
  region = "us-east-1"
}

variable "environments" {
  type = map(object({
    instance_type = string
  }))
  default = {
    dev     = { instance_type = "t3.micro" }
    staging = { instance_type = "t3.small" }
  }
}

module "web" {
  source   = "../../modules/ec2-web"
  for_each = var.environments

  name          = "demo"
  env           = each.key
  instance_type = each.value.instance_type
  tags          = { Owner = "learner" }
}

output "urls" {
  value = { for env, m in module.web : env => m.url }
}
