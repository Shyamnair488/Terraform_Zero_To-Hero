variable "project_id" {
  description = "Your Google Cloud project ID (replaces YOUR_PROJECT_ID in the original)"
  type        = string
}

variable "region" {
  type    = string
  default = "us-central1"
}

variable "bucket_name" {
  description = "Globally unique bucket name (replaces YOUR_UNIQUE_BUCKET_NAME)"
  type        = string
}
