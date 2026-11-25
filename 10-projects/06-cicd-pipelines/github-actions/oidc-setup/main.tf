# One-time setup: lets GitHub Actions assume an AWS role WITHOUT stored access keys (OpenID Connect).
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

variable "github_repo" {
  description = "owner/repo that may assume the role, e.g. myuser/terraform-zero-to-hero"
  type        = string
}

variable "state_bucket" {
  description = "S3 bucket holding Terraform state (from module 06 bootstrap)"
  type        = string
}

# NOTE: if your account already has the GitHub OIDC provider, import it or reference it with a data source instead.
resource "aws_iam_openid_connect_provider" "github" {
  url            = "https://token.actions.githubusercontent.com"
  client_id_list = ["sts.amazonaws.com"]
}

data "aws_iam_policy_document" "trust" {
  statement {
    actions = ["sts:AssumeRoleWithWebIdentity"]
    principals {
      type        = "Federated"
      identifiers = [aws_iam_openid_connect_provider.github.arn]
    }
    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:aud"
      values   = ["sts.amazonaws.com"]
    }
    # Only THIS repository can assume the role (tighten further with :ref:refs/heads/main or an environment)
    condition {
      test     = "StringLike"
      variable = "token.actions.githubusercontent.com:sub"
      values   = ["repo:${var.github_repo}:*"]
    }
  }
}

resource "aws_iam_role" "github_actions" {
  name               = "github-actions-terraform"
  assume_role_policy = data.aws_iam_policy_document.trust.json
}

# Demo permissions: S3 only (what the demo infra needs). Real projects: least privilege for YOUR resources.
resource "aws_iam_role_policy_attachment" "s3" {
  role       = aws_iam_role.github_actions.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonS3FullAccess"
}

output "role_arn" {
  description = "Store this as the GitHub secret AWS_ROLE_ARN"
  value       = aws_iam_role.github_actions.arn
}

output "state_bucket" {
  value = var.state_bucket
}
