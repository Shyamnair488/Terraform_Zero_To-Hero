terraform {
  required_version = ">= 1.9.0"
  required_providers {
    local = {
      source  = "hashicorp/local"
      version = "~> 2.5"
    }
  }
}

variable "message" {
  type    = string
  default = "version 1"
}

resource "local_file" "note" {
  filename = "${path.module}/note.txt"
  content  = var.message
}

output "note_path" {
  value = local_file.note.filename
}
