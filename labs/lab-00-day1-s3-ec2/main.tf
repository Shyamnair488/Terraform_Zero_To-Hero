# Your Day-1 test, corrected. Creates a private S3 bucket and one EC2 instance.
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

provider "aws" {
  region = "us-east-1"
}

# S3 bucket names are GLOBAL, so a fixed name like "khaskdh123123" can already be taken -> add a random suffix.
resource "random_id" "suffix" {
  byte_length = 4
}

resource "aws_s3_bucket" "my_bucket" {
  bucket = "my-first-tf-bucket-${random_id.suffix.hex}"
  # `acl = "private"` (your original) is deprecated: new buckets are private by default.

  tags = {
    Name        = "My bucket"
    Environment = "Dev"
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

resource "aws_instance" "my_instance" {
  ami           = data.aws_ami.al2023.id # your hard-coded ami-0c55b159cbfafe1f0 is outdated / region-specific
  instance_type = "t3.micro"             # t2.micro is not free-tier eligible in every region/account any more

  tags = {
    Name = "MyInstance"
  }
}

output "bucket" {
  value = aws_s3_bucket.my_bucket.id
}

output "instance_id" {
  value = aws_instance.my_instance.id
}
