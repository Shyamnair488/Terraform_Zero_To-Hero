terraform {
  required_version = ">= 1.9.0"
  required_providers {
    local = {
      source  = "hashicorp/local"
      version = "~> 2.5"
    }
  }
}

locals {
  # One config map, selected by the CURRENT WORKSPACE NAME
  config = {
    default = { instance_type = "t3.nano", replicas = 1, volume_gb = 8 }
    dev     = { instance_type = "t3.micro", replicas = 1, volume_gb = 8 }
    staging = { instance_type = "t3.small", replicas = 2, volume_gb = 10 }
    prod    = { instance_type = "m5.large", replicas = 3, volume_gb = 12 }
  }

  # lookup(map, key, fallback): unknown workspace names get the "default" settings
  settings = lookup(local.config, terraform.workspace, local.config["default"])
}

# Resource names include the workspace so you can SEE the isolation on disk.
resource "local_file" "env_report" {
  filename = "${path.module}/out/${terraform.workspace}-report.txt"
  content  = <<-EOT
    workspace     = ${terraform.workspace}
    instance_type = ${local.settings.instance_type}
    replicas      = ${local.settings.replicas}
    volume_gb     = ${local.settings.volume_gb}
  EOT
}

output "workspace" {
  value = terraform.workspace
}

output "settings" {
  value = local.settings
}
