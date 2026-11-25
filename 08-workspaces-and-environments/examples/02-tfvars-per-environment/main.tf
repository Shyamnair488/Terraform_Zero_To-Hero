terraform {
  required_version = ">= 1.9.0"
  required_providers {
    local = {
      source  = "hashicorp/local"
      version = "~> 2.5"
    }
  }
}

variable "env" {
  type = string
}

variable "instance_type" {
  type = string
}

variable "replicas" {
  type = number
}

resource "local_file" "env_report" {
  filename = "${path.module}/out/${var.env}.txt"
  content  = "env=${var.env} type=${var.instance_type} replicas=${var.replicas}\n"
}
