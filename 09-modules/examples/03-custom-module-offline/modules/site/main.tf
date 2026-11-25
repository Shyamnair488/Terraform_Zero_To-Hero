terraform {
  required_providers {
    local = {
      source  = "hashicorp/local"
      version = ">= 2.5.0"
    }
  }
}

locals {
  page_names = [for i in range(var.pages) : "page-${i + 1}"]
}

resource "local_file" "page" {
  for_each = toset(local.page_names)
  filename = "${var.output_dir}/${var.name}/${each.key}.html"
  content  = "<h1>${var.name}: ${each.key}</h1>\n"
}
