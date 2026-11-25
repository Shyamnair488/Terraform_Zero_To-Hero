# ---------------------------------------------------------------------------
# "Setup on AWS EC2": launch a ready-to-use Terraform workstation in the cloud.
# Connect with AWS Session Manager (no SSH key, no open port 22 needed) or SSH.
# Cost: t3.small ~ $0.02/hour. DESTROY when finished.
# ---------------------------------------------------------------------------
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
  default_tags {
    tags = {
      Project   = "tf-workstation"
      ManagedBy = "Terraform"
    }
  }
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

# ---- IAM role so the instance itself can call AWS (no access keys stored on disk) ----
data "aws_iam_policy_document" "ec2_assume" {
  statement {
    actions = ["sts:AssumeRole"]
    principals {
      type        = "Service"
      identifiers = ["ec2.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "workstation" {
  name_prefix        = "tf-workstation-"
  assume_role_policy = data.aws_iam_policy_document.ec2_assume.json
}

resource "aws_iam_role_policy_attachment" "ssm" {
  role       = aws_iam_role.workstation.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

resource "aws_iam_role_policy_attachment" "permissions" {
  role       = aws_iam_role.workstation.name
  policy_arn = var.workstation_policy_arn
}

resource "aws_iam_instance_profile" "workstation" {
  name_prefix = "tf-workstation-"
  role        = aws_iam_role.workstation.name
}

# ---- Security group: SSH only if you provide your IP ----
resource "aws_security_group" "workstation" {
  name_prefix = "tf-workstation-"
  description = "Terraform workstation"
  vpc_id      = data.aws_vpc.default.id

  dynamic "ingress" {
    for_each = var.ssh_cidr == null ? [] : [var.ssh_cidr]
    content {
      description = "SSH from my IP"
      from_port   = 22
      to_port     = 22
      protocol    = "tcp"
      cidr_blocks = [ingress.value]
    }
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_instance" "workstation" {
  ami                    = data.aws_ami.al2023.id
  instance_type          = var.instance_type
  key_name               = var.key_name
  iam_instance_profile   = aws_iam_instance_profile.workstation.name
  vpc_security_group_ids = [aws_security_group.workstation.id]
  user_data              = file("${path.module}/user_data.sh")

  metadata_options {
    http_tokens = "required" # IMDSv2 only
  }

  root_block_device {
    volume_size = 20
    volume_type = "gp3"
    encrypted   = true
  }

  tags = {
    Name = "terraform-workstation"
  }
}
