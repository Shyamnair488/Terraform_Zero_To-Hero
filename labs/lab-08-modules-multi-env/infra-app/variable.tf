variable "env" {
  description = "The environment (dev, staging, prod) - used in every resource name"
  type        = string
}

variable "bucket_name" {
  description = "Base name of the S3 bucket"
  type        = string
}

variable "aws_instance_type" {
  description = "The type of instance to use"
  type        = string
}

variable "aws_ami" {
  description = "AMI to use. null = latest Amazon Linux 2023"
  type        = string
  default     = null
}

variable "instance_count" {
  description = "Number of EC2 instances to create"
  type        = number
}

variable "dynamodb_table_name" {
  description = "Base name of the DynamoDB table"
  type        = string
}

variable "hash_key" {
  description = "The hash key (and its attribute name) for the DynamoDB table"
  type        = string
}
