variable "region" {
  type    = string
  default = "us-east-1"
}

variable "environment" {
  description = "dev, staging or prod (chosen by the pipeline)"
  type        = string
  default     = "dev"

  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "environment must be dev, staging or prod."
  }
}
