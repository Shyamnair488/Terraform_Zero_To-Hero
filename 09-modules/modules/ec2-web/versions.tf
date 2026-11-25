terraform {
  required_version = ">= 1.9.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.0, < 7.0" # modules declare a RANGE; the root module picks the exact version
    }
  }
}
