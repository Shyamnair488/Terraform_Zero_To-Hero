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
  description = "Kubernetes version (your original used 1.33). Check the versions EKS currently supports."
  type        = string
  default     = "1.33"
}

variable "vpc_cidr" {
  description = "VPC CIDR block"
  type        = string
  default     = "10.0.0.0/16"
}

variable "az_count" {
  type    = number
  default = 2
}

variable "enable_nat_gateway" {
  description = <<-EOT
    true  = nodes in PRIVATE subnets behind a NAT gateway (production pattern, +$0.045/h)
    false = nodes in PUBLIC subnets with public IPs and no NAT (what your original project did - cheaper, less secure)
  EOT
  type        = bool
  default     = true
}

variable "node_instance_types" {
  type    = list(string)
  default = ["t3.medium"]
}

variable "node_min_size" {
  type    = number
  default = 1
}

variable "node_max_size" {
  type    = number
  default = 3
}

variable "node_desired_size" {
  type    = number
  default = 2
}

variable "admin_principal_arns" {
  description = <<-EOT
    IAM users/roles to make cluster admins, e.g. ["arn:aws:iam::123456789012:user/YOUR_NAME"].
    This REPLACES the manual aws-auth ConfigMap patch from your original project (see ../k8s-app/rbac).
    The identity that runs `terraform apply` is already an admin (enable_cluster_creator_admin_permissions).
  EOT
  type        = list(string)
  default     = []
}

variable "endpoint_public_access_cidrs" {
  description = "CIDRs allowed to call the public Kubernetes API. Restrict to your IP/32 when possible."
  type        = list(string)
  default     = ["0.0.0.0/0"]
}
