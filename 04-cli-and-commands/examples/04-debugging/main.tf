# The FIXED version of broken-main.tf.txt
terraform {
  required_version = ">= 1.9.0"
  required_providers {
    local = {
      source  = "hashicorp/local"
      version = "~> 2.5"
    }
  }
}

variable "name" {
  type    = string
  default = "debugger"
}

resource "local_file" "greeting" {
  filename = "${path.module}/greeting.txt"
  content  = "Hello, ${var.name}" # fix 1: var.name
}

resource "local_file" "copy" {
  count    = 3 # fix 3: count must be a number
  filename = "${path.module}/copy-${count.index}.txt"
  content  = local_file.greeting.content # fix 2: correct resource name
}

output "path" {
  value = local_file.greeting.filename # fix 4: the attribute is "filename"
}
