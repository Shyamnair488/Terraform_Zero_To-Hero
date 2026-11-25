variable "name" {
  description = "Base name used for all resources"
  type        = string
}

variable "env" {
  description = "Environment name (dev, staging, prod)"
  type        = string

  validation {
    condition     = contains(["dev", "staging", "prod"], var.env)
    error_message = "env must be dev, staging or prod."
  }
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t3.micro"
}

variable "ami_id" {
  description = "AMI to use. null = latest Amazon Linux 2023"
  type        = string
  default     = null
}

variable "vpc_id" {
  description = "VPC for the security group. null = default VPC. If you set this, also set subnet_id."
  type        = string
  default     = null
}

variable "subnet_id" {
  description = "Subnet for the instance. null = default subnet of the default VPC."
  type        = string
  default     = null
}

variable "user_data" {
  description = "Bootstrap script. Default installs Apache with a hello page."
  type        = string
  default     = null
}

variable "http_cidr_blocks" {
  description = "CIDRs allowed to reach port 80"
  type        = list(string)
  default     = ["0.0.0.0/0"]
}

variable "root_volume_size" {
  description = "Root volume size in GB (bigger in prod by default)"
  type        = number
  default     = null
}

variable "tags" {
  description = "Extra tags"
  type        = map(string)
  default     = {}
}
