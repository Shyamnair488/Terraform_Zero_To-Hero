# ---------------------------------------------------------------------------
# Your FIRST Terraform configuration - costs $0, needs NO cloud account.
# It uses two tiny providers (random + local) to create a file on your laptop.
# ---------------------------------------------------------------------------
terraform {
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

# resource "<TYPE>" "<LOCAL NAME>" { ...arguments... }
resource "random_pet" "name" {
  length    = 2
  separator = "-"
}

resource "local_file" "hello" {
  # Referencing another resource creates an implicit dependency:
  # Terraform knows random_pet must exist BEFORE local_file.
  content  = "Hello from Terraform, ${random_pet.name.id}!\n"
  filename = "${path.module}/hello.txt"
}

output "pet_name" {
  description = "The randomly generated name"
  value       = random_pet.name.id
}

output "file_path" {
  value = local_file.hello.filename
}
