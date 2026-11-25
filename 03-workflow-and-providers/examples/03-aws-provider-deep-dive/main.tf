# ---------------------------------------------------------------------------
# AWS provider deep dive. Creates only S3 buckets (pennies/free tier) to show:
#   default_tags, multiple regions with alias, data sources, auth options.
# ---------------------------------------------------------------------------
terraform {
  required_version = ">= 1.9.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.6"
    }
  }
}

# ---- Default provider (primary region) ----
provider "aws" {
  region = var.primary_region

  # Authentication - Terraform tries these in order. Prefer the first ones; NEVER hard-code keys.
  #   1. env vars: AWS_ACCESS_KEY_ID / AWS_SECRET_ACCESS_KEY / AWS_SESSION_TOKEN
  #   2. profile:  profile = "my-sso-profile"   (or AWS_PROFILE)
  #   3. role assumption (cross-account / least privilege):
  #      assume_role { role_arn = "arn:aws:iam::123456789012:role/terraform" }
  #   4. instance / task role (EC2, ECS, CodeBuild) and OIDC in GitHub Actions - no keys at all.

  # Tags automatically applied to EVERY taggable resource this provider creates.
  default_tags {
    tags = {
      Project   = "terraform-zero-to-hero"
      ManagedBy = "Terraform"
      Module    = "03-aws-provider-deep-dive"
    }
  }
}

# ---- Aliased provider (second region) ----
provider "aws" {
  alias  = "secondary"
  region = var.secondary_region
  default_tags {
    tags = {
      Project   = "terraform-zero-to-hero"
      ManagedBy = "Terraform"
      Module    = "03-aws-provider-deep-dive"
    }
  }
}

# ---- Data sources: read facts about the account (no cost, no creation) ----
data "aws_caller_identity" "me" {}

data "aws_region" "current" {}

data "aws_availability_zones" "available" {
  state = "available"
}

data "aws_ami" "al2023" {
  most_recent = true
  owners      = ["amazon"]
  filter {
    name   = "name"
    values = ["al2023-ami-2023.*-x86_64"]
  }
}

# Bucket names are global, so add a random suffix.
resource "random_id" "suffix" {
  byte_length = 3
}

resource "aws_s3_bucket" "primary" {
  bucket        = "tfzh-primary-${random_id.suffix.hex}"
  force_destroy = true # lets `terraform destroy` delete non-empty buckets (learning only!)
}

resource "aws_s3_bucket" "secondary" {
  provider      = aws.secondary
  bucket        = "tfzh-secondary-${random_id.suffix.hex}"
  force_destroy = true
}

# Best-practice hardening, one resource per concern (AWS provider v4+ style)
resource "aws_s3_bucket_public_access_block" "primary" {
  bucket                  = aws_s3_bucket.primary.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_versioning" "primary" {
  bucket = aws_s3_bucket.primary.id
  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "primary" {
  bucket = aws_s3_bucket.primary.id
  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}
