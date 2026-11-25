variable "region" {
  type    = string
  default = "us-east-1"
}

variable "bucket_name" {
  description = "State bucket name. null = tfstate-<account-id>-<region>"
  type        = string
  default     = null
}

variable "force_destroy" {
  description = "Allow destroying a NON-empty bucket (learning only - keep false in real life)"
  type        = bool
  default     = false
}

variable "create_dynamodb_table" {
  description = "Create the legacy DynamoDB lock table (set false if you use use_lockfile)"
  type        = bool
  default     = true
}

variable "dynamodb_table_name" {
  type    = string
  default = "terraform-state-lock"
}
