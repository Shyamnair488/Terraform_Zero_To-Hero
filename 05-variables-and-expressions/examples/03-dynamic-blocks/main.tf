# Dynamic blocks generate REPEATED NESTED BLOCKS (like many `ingress` rules) from a collection.
# Needs AWS credentials. Security groups are free.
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

variable "ingress_rules" {
  description = "One object per firewall rule"
  type = list(object({
    description = string
    port        = number
    cidr        = string
  }))
  default = [
    { description = "HTTP", port = 80, cidr = "0.0.0.0/0" },
    { description = "HTTPS", port = 443, cidr = "0.0.0.0/0" },
    { description = "App", port = 8080, cidr = "10.0.0.0/8" },
  ]
}

variable "enable_ssh" {
  type    = bool
  default = false
}

data "aws_vpc" "default" {
  default = true
}

resource "aws_security_group" "web" {
  name_prefix = "dynamic-demo-"
  description = "Generated with dynamic blocks"
  vpc_id      = data.aws_vpc.default.id

  # One ingress block per list item
  dynamic "ingress" {
    for_each = var.ingress_rules
    content {
      description = ingress.value.description
      from_port   = ingress.value.port
      to_port     = ingress.value.port
      protocol    = "tcp"
      cidr_blocks = [ingress.value.cidr]
    }
  }

  # Optional block: zero or one copy, switched by a bool
  dynamic "ingress" {
    for_each = var.enable_ssh ? [22] : []
    content {
      description = "SSH"
      from_port   = ingress.value
      to_port     = ingress.value
      protocol    = "tcp"
      cidr_blocks = ["203.0.113.0/24"] # documentation range; put YOUR IP here
    }
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

output "open_ports" {
  value = [for r in var.ingress_rules : r.port]
}

output "security_group_id" {
  value = aws_security_group.web.id
}
