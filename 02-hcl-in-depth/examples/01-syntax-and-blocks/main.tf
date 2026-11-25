# One example that uses ALL five core block types.
terraform { # <- settings block
  required_version = ">= 1.9.0"
  required_providers {
    random = {
      source  = "hashicorp/random"
      version = "~> 3.6"
    }
    local = {
      source  = "hashicorp/local"
      version = "~> 2.5"
    }
  }
}

provider "local" {} # 1) PROVIDER  - which plugin/platform to talk to

variable "project" { # 2) VARIABLE  - an input
  description = "Project name"
  type        = string
  default     = "hcl-demo"
}

locals { # (bonus) LOCALS - named expressions, internal to the module
  greeting = "Welcome to ${var.project}"
}

resource "random_integer" "lucky" { # 3) RESOURCE  - something Terraform creates/manages
  min = 1                           # <- an ARGUMENT (name = value) you SET
  max = 100
}

module "greeter" { # 4) MODULE    - reuse a folder of Terraform code
  source = "./modules/greeter"
  name   = var.project
}

resource "local_file" "out" {
  filename = "${path.module}/out.txt"
  content  = <<-EOT
    ${local.greeting}
    Lucky number: ${random_integer.lucky.result}
    ${module.greeter.message}
  EOT
  # random_integer.lucky.result is an ATTRIBUTE you READ (computed by the provider)
}

output "message" { # 5) OUTPUT    - a value shown after apply / exported from a module
  description = "Message produced by the child module"
  value       = module.greeter.message
}
