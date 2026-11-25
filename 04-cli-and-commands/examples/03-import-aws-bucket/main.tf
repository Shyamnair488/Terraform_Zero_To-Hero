# Adopt an EXISTING S3 bucket (created by hand) into Terraform with an `import` block.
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

variable "bucket_name" {
  description = "Name of the pre-existing bucket you created with the AWS CLI"
  type        = string
}

import {
  to = aws_s3_bucket.adopted
  id = var.bucket_name
}

resource "aws_s3_bucket" "adopted" {
  bucket = var.bucket_name
}
