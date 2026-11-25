# Your "terraform-ec2-variables-output" project: the smallest useful EC2 example.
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

# Original used a hard-coded AMI ("ami-096ef200a877f36af"); a data source never goes stale.
data "aws_ami" "al2023" {
  most_recent = true
  owners      = ["amazon"]
  filter {
    name   = "name"
    values = ["al2023-ami-2023.*-x86_64"]
  }
}

resource "aws_instance" "webserver" {
  ami           = data.aws_ami.al2023.id
  instance_type = var.micro
  count         = 1

  tags = {
    Name = "WebServer"
  }
}
