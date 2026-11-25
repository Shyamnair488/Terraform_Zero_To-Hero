variable "aws_region" {
  description = "AWS region to deploy into"
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Name prefix used for all resources"
  type        = string
  default     = "villa-haven"
}

variable "instance_type" {
  description = "EC2 instance type (t3.small or larger recommended: the Vite build needs ~2 GB RAM)"
  type        = string
  default     = "t3.small"
}

variable "root_volume_size" {
  description = "Root EBS volume size in GB"
  type        = number
  default     = 20
}

variable "github_repo_url" {
  description = "GitHub repository (Vite/React app) to build and publish"
  type        = string
  default     = "https://github.com/Shyamnair488/villa-haven-book.git"
}

variable "key_name" {
  description = "Existing EC2 key pair name for SSH. Leave null to disable SSH completely."
  type        = string
  default     = null
}

variable "ssh_cidr_blocks" {
  description = "CIDR blocks allowed to SSH (only used when key_name is set). Restrict to your IP, e.g. [\"203.0.113.10/32\"]"
  type        = list(string)
  default     = ["0.0.0.0/0"]
}
