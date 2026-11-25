variable "region" {
  description = "AWS region"
  type        = string
  default     = "us-east-1"
}

variable "cluster_name" {
  description = "EKS cluster name"
  type        = string
  default     = "my-eks-cluster"
}

variable "kubernetes_version" {
  description = "Kubernetes version. Check which versions EKS currently supports (older ones cost extra after standard support ends)."
  type        = string
  default     = "1.33"
}

variable "vpc_cidr" {
  description = "VPC CIDR block"
  type        = string
  default     = "10.0.0.0/16"
}

variable "az_count" {
  description = "Number of Availability Zones (EKS needs at least 2)"
  type        = number
  default     = 2

  validation {
    condition     = var.az_count >= 2 && var.az_count <= 3
    error_message = "EKS needs subnets in at least 2 AZs; use 2 or 3."
  }
}

variable "node_instance_types" {
  description = "Instance types for the managed node group"
  type        = list(string)
  default     = ["t3.medium"]
}

variable "node_desired_size" {
  type    = number
  default = 2
}

variable "node_min_size" {
  type    = number
  default = 1
}

variable "node_max_size" {
  type    = number
  default = 3
}

variable "admin_cidr" {
  description = "CIDR allowed to reach the public Kubernetes API endpoint. Restrict to YOUR IP/32 when you can."
  type        = string
  default     = "0.0.0.0/0"
}

variable "enabled_cluster_log_types" {
  description = "Control-plane logs to send to CloudWatch (they cost money). Options: api, audit, authenticator, controllerManager, scheduler"
  type        = list(string)
  default     = []
}
