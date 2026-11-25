variable "region" {
  type    = string
  default = "us-east-1"
}

variable "env" {
  description = "dev | staging | prod. MUST match the selected Terraform workspace (checked by a precondition)."
  type        = string

  validation {
    condition     = contains(["dev", "staging", "prod"], var.env)
    error_message = "env must be dev, staging or prod."
  }
}

variable "instance_count" {
  description = "Number of web servers"
  type        = number
  default     = 1
}

variable "instance_type" {
  type    = string
  default = "t3.micro"
}

variable "ssh_cidr" {
  description = "CIDR allowed to SSH (Ansible connects over SSH). null = your current public IP."
  type        = string
  default     = null
}

variable "run_ansible" {
  description = "Let Terraform run ansible-playbook itself (local-exec) after creating the servers"
  type        = bool
  default     = false
}
