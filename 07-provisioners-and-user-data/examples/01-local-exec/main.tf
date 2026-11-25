terraform {
  required_version = ">= 1.9.0"
}

variable "who" {
  type    = string
  default = "world"
}

# terraform_data is the built-in replacement for the old null_resource. No provider needed.
resource "terraform_data" "hello" {
  # Re-run the provisioners whenever this value changes
  triggers_replace = [var.who]

  # Runs after the resource is created
  provisioner "local-exec" {
    command = "echo 'Hello, ${var.who}! created at '$(date) | tee ${path.module}/provisioner.log"
  }

  # Environment variables + custom interpreter
  provisioner "local-exec" {
    interpreter = ["/bin/bash", "-c"]
    command     = "echo \"Greeting target is $TARGET\" >> ${path.module}/provisioner.log"
    environment = {
      TARGET = var.who
    }
  }

  # Runs only on destroy
  provisioner "local-exec" {
    when    = destroy
    command = "echo 'Goodbye!' >> ${path.module}/provisioner.log"
  }

  # A failing, non-critical command: continue instead of aborting
  provisioner "local-exec" {
    command    = "exit 1"
    on_failure = continue
  }
}
