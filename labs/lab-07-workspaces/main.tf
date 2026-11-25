terraform {
  required_version = ">= 1.9.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
    tls = {
      source  = "hashicorp/tls"
      version = "~> 4.0"
    }
    local = {
      source  = "hashicorp/local"
      version = "~> 2.0"
    }
  }
}

provider "aws" {
  region = "us-east-1"
}

data "aws_vpc" "default" {
  default = true
}

# Latest Amazon Linux 2023 AMI - AMI IDs differ per region and go stale, so look it up
data "aws_ami" "al2023" {
  most_recent = true
  owners      = ["amazon"]
  filter {
    name   = "name"
    values = ["al2023-ami-2023.*-x86_64"]
  }
}

locals {
  ami_id = coalesce(var.aws_ami, data.aws_ami.al2023.id)
}

# ---- Generate an SSH key pair ----
resource "tls_private_key" "my_key_pair" {
  algorithm = "RSA"
  rsa_bits  = 4096
}

resource "aws_key_pair" "my_key_pair" {
  key_name_prefix = "MyKeyPair-"
  public_key      = tls_private_key.my_key_pair.public_key_openssh
}

# Save the private key locally for SSH access (*.pem is git-ignored)
resource "local_file" "private_key" {
  content         = tls_private_key.my_key_pair.private_key_pem
  filename        = "${path.module}/MyKeyPair.pem"
  file_permission = "0400"
}

# ---- Security group + rules (the newer one-rule-per-resource style) ----
resource "aws_security_group" "my_security_group" {
  name_prefix = "MySecurityGroup-"
  description = "Allow SSH, HTTP, and HTTPS traffic"
  vpc_id      = data.aws_vpc.default.id
}

resource "aws_vpc_security_group_ingress_rule" "allow_ssh" {
  security_group_id = aws_security_group.my_security_group.id
  cidr_ipv4         = var.ssh_cidr # restrict to YOUR IP/32 for anything beyond a lab
  from_port         = 22
  to_port           = 22
  ip_protocol       = "tcp"
}

resource "aws_vpc_security_group_ingress_rule" "allow_http" {
  security_group_id = aws_security_group.my_security_group.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 80
  to_port           = 80
  ip_protocol       = "tcp"
}

resource "aws_vpc_security_group_ingress_rule" "allow_https" {
  security_group_id = aws_security_group.my_security_group.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 443
  to_port           = 443
  ip_protocol       = "tcp"
}

resource "aws_vpc_security_group_egress_rule" "allow_all_outbound" {
  security_group_id = aws_security_group.my_security_group.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
}

locals {
  env = terraform.workspace # <- the workspace name drives everything

  instance_type = {
    default = "t3.micro"
    dev     = "t3.micro"
    staging = "t3.small"
    prod    = "t3.small"
  }
}

resource "aws_instance" "my_instance" {
  ami                         = local.ami_id
  instance_type               = lookup(local.instance_type, local.env, "t3.micro")
  key_name                    = aws_key_pair.my_key_pair.key_name
  vpc_security_group_ids      = [aws_security_group.my_security_group.id]
  associate_public_ip_address = true
  user_data                   = file("${path.module}/bootstrapscript.sh")

  tags = {
    Name = "MyInstance-${local.env}"
    Env  = local.env
  }

  root_block_device {
    volume_type = "gp3"
    volume_size = local.env == "prod" ? 12 : 8
  }
}
