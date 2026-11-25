data "aws_ami" "al2023" {
  count       = var.ami_id == null ? 1 : 0
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-2023.*-x86_64"]
  }
}

data "aws_vpc" "default" {
  count   = var.vpc_id == null ? 1 : 0
  default = true
}

locals {
  prefix = "${var.name}-${var.env}"
  ami_id = coalesce(var.ami_id, one(data.aws_ami.al2023[*].id))
  vpc_id = coalesce(var.vpc_id, one(data.aws_vpc.default[*].id))
  volume = coalesce(var.root_volume_size, var.env == "prod" ? 20 : 8)

  default_user_data = <<-EOT
    #!/bin/bash
    dnf install -y httpd
    systemctl enable --now httpd
    echo "<h1>${local.prefix}</h1><p>Built by the ec2-web module</p>" > /var/www/html/index.html
  EOT

  tags = merge(var.tags, {
    Name        = local.prefix
    Environment = var.env
    ManagedBy   = "Terraform"
  })
}

resource "aws_security_group" "this" {
  name_prefix = "${local.prefix}-"
  description = "HTTP for ${local.prefix}"
  vpc_id      = local.vpc_id
  tags        = local.tags

  ingress {
    description = "HTTP"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = var.http_cidr_blocks
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_instance" "this" {
  ami                         = local.ami_id
  instance_type               = var.instance_type
  subnet_id                   = var.subnet_id
  vpc_security_group_ids      = [aws_security_group.this.id]
  associate_public_ip_address = true
  user_data                   = coalesce(var.user_data, local.default_user_data)
  tags                        = local.tags

  metadata_options {
    http_tokens = "required" # IMDSv2
  }

  root_block_device {
    volume_type = "gp3"
    volume_size = local.volume
    encrypted   = true
  }
}
