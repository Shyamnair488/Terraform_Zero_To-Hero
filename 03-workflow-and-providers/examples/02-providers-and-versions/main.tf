# Providers explained: source address, version constraints, aliases and multiple providers.
terraform {
  required_version = ">= 1.9.0"

  required_providers {
    random = {
      source  = "hashicorp/random" # <namespace>/<type> on registry.terraform.io
      version = "~> 3.6"           # >= 3.6.0 and < 4.0.0 (allows minor/patch updates only)
    }
    local = {
      source  = "hashicorp/local"
      version = ">= 2.5.0, < 3.0.0" # same idea, written long-hand
    }
    time = {
      source  = "hashicorp/time"
      version = "~> 0.12"
    }
  }
}

# A provider with no config still works (defaults are fine for these).
provider "random" {}

# ALIAS: two configurations of the same provider (the AWS version of this = two regions).
provider "local" {
  alias = "second"
}

resource "random_id" "id" {
  byte_length = 4
}

resource "local_file" "a" {
  filename = "${path.module}/out/a.txt"
  content  = "default provider: ${random_id.id.hex}"
}

resource "local_file" "b" {
  provider = local.second # pick the aliased provider explicitly
  filename = "${path.module}/out/b.txt"
  content  = "aliased provider: ${random_id.id.hex}"
}

# time_sleep: a utility resource to wait between steps
resource "time_sleep" "wait" {
  depends_on      = [local_file.a]
  create_duration = "2s"
}

output "hex" {
  value = random_id.id.hex
}
