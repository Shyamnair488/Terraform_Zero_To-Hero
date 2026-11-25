terraform {
  required_version = ">= 1.10.0" # use_lockfile needs 1.10+
  required_providers {
    random = {
      source  = "hashicorp/random"
      version = "~> 3.6"
    }
  }

  # PARTIAL configuration: values come from backend.hcl, because the backend block
  # cannot contain variables. Run: terraform init -backend-config=backend.hcl
  backend "s3" {}
}

resource "random_pet" "demo" {
  length = 3
}

output "pet" {
  value = random_pet.demo.id
}
