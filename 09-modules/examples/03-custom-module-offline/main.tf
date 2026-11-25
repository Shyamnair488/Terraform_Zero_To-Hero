terraform {
  required_version = ">= 1.9.0"
  required_providers {
    local = {
      source  = "hashicorp/local"
      version = "~> 2.5"
    }
  }
}

variable "sites" {
  type = map(object({ pages = number }))
  default = {
    blog = { pages = 3 }
    shop = { pages = 5 }
    wiki = { pages = 2 }
  }
}

module "site" {
  source   = "./modules/site"
  for_each = var.sites

  name       = each.key
  pages      = each.value.pages
  output_dir = "${path.module}/out"
}

output "summary" {
  value = { for k, m in module.site : k => m.page_files }
}
