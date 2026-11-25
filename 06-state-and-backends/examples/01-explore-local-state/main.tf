terraform {
  required_version = ">= 1.9.0"
  required_providers {
    random = {
      source  = "hashicorp/random"
      version = "~> 3.6"
    }
  }
}

resource "random_pet" "demo" {
  length = 2
}

resource "random_password" "secret" {
  length  = 16
  special = false
}

output "pet" {
  value = random_pet.demo.id
}

# Look: this output is marked sensitive, yet the value is in terraform.tfstate in PLAIN TEXT.
output "secret" {
  value     = random_password.secret.result
  sensitive = true
}
