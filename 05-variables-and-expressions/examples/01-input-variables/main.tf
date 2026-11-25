terraform {
  required_version = ">= 1.9.0"
}

# ---------- every variable type ----------
variable "app_name" {
  description = "string with a default"
  type        = string
  default     = "demo"
}

variable "replicas" {
  description = "number"
  type        = number
  default     = 2
}

variable "debug" {
  description = "bool"
  type        = bool
  default     = false
}

variable "subnets" {
  description = "list(string)"
  type        = list(string)
  default     = ["10.0.1.0/24", "10.0.2.0/24"]
}

variable "tags" {
  description = "map(string)"
  type        = map(string)
  default     = { team = "platform" }
}

variable "server" {
  description = "object with fixed attributes"
  type = object({
    name = string
    cpu  = number
    spot = optional(bool, false) # optional attribute with a default
  })
  default = {
    name = "web"
    cpu  = 2
  }
}

variable "env" {
  description = "validated input"
  type        = string
  default     = "dev"
  validation {
    condition     = contains(["dev", "staging", "prod"], var.env)
    error_message = "env must be one of: dev, staging, prod."
  }
}

variable "db_password" {
  description = "sensitive: hidden in plan/apply output (but STILL stored in state!)"
  type        = string
  sensitive   = true
  default     = "change-me"
}

output "summary" {
  value = {
    app      = var.app_name
    replicas = var.replicas
    debug    = var.debug
    subnets  = var.subnets
    tags     = var.tags
    server   = var.server
    env      = var.env
  }
}

output "password_length" {
  value = nonsensitive(length(var.db_password)) # length derived from a sensitive value must be unwrapped explicitly
}

output "password" {
  value     = var.db_password
  sensitive = true # outputs derived from sensitive values must be marked too
}
