variable "bucket_name" {
  description = "Globally unique S3 bucket name for remote state. CHANGE THIS if the default is taken."
  type        = string
  default     = "shyam-remote-state-bucket"
}

variable "dynamodb_table_name" {
  type    = string
  default = "Shyam-DynamoDB-Table"
}

variable "create_dynamodb_table" {
  description = "Create the legacy lock table (not needed with use_lockfile)"
  type        = bool
  default     = true
}
