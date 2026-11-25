terraform {
  required_version = ">= 1.9.0"
  required_providers {
    local = {
      source  = "hashicorp/local"
      version = "~> 2.5"
    }
  }
}

resource "local_file" "old_name" {
  filename = "${path.module}/out/data.txt"
  content  = "important data\n"
}

resource "local_file" "extra" {
  filename = "${path.module}/out/extra.txt"
  content  = "extra\n"
}

# STEP 3 of the README: rename the resource above to `new_name`, then uncomment this block.
# moved {
#   from = local_file.old_name
#   to   = local_file.new_name
# }
