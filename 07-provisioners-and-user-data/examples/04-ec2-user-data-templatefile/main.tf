# User data: a script EC2 runs ONCE at first boot (via cloud-init). No SSH needed.
# Shows the 3 ways to supply it. Needs AWS credentials. Cost: t3.micro.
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

data "aws_ami" "al2023" {
  most_recent = true
  owners      = ["amazon"]
  filter {
    name   = "name"
    values = ["al2023-ami-2023.*-x86_64"]
  }
}

data "aws_vpc" "default" {
  default = true
}

resource "aws_security_group" "web" {
  name_prefix = "user-data-demo-"
  vpc_id      = data.aws_vpc.default.id
  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

locals {
  # Way 1: inline heredoc
  inline_script = <<-EOT
    #!/bin/bash
    dnf install -y httpd
    systemctl enable --now httpd
    echo "<h1>Inline user data</h1>" > /var/www/html/index.html
  EOT

  # Way 2: plain file()        -> user_data = file("${path.module}/static.sh")
  # Way 3: templatefile() with variables  (used below)
  rendered = templatefile("${path.module}/install.sh.tftpl", {
    site_title = var.site_title
    env        = var.env
    packages   = ["httpd", "git"]
  })
}

resource "aws_instance" "web" {
  ami                    = data.aws_ami.al2023.id
  instance_type          = "t3.micro"
  vpc_security_group_ids = [aws_security_group.web.id]

  user_data                   = local.rendered # swap for local.inline_script to compare
  user_data_replace_on_change = true           # changing the script REPLACES the instance (user data only runs at first boot)

  tags = {
    Name = "user-data-demo-${var.env}"
  }
}

output "website_url" {
  value = "http://${aws_instance.web.public_ip}"
}

output "debug_hint" {
  value = "On the instance: sudo cat /var/log/cloud-init-output.log"
}
