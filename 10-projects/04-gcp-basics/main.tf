# Your "terraform-gcp" root example, made reusable with variables.
# Same Terraform workflow, different provider -> the point of Terraform being multi-cloud.
terraform {
  required_version = ">= 1.9.0"
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 6.0"
    }
  }
}

provider "google" {
  project = var.project_id
  region  = var.region
}

resource "google_storage_bucket" "demo" {
  name                        = var.bucket_name
  location                    = "US"
  uniform_bucket_level_access = true
  force_destroy               = true
}
