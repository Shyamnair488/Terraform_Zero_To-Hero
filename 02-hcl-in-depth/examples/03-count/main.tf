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

variable "server_count" {
  description = "How many 'servers' to create"
  type        = number
  default     = 3
}

# count = N creates N copies, addressed as random_pet.server[0], [1], [2]...
resource "random_pet" "server" {
  count  = var.server_count
  prefix = "web-${count.index}" # count.index = 0,1,2...
  length = 1
}

resource "local_file" "server" {
  count    = var.server_count
  filename = "${path.module}/out/server-${count.index + 1}.txt"
  content  = "I am ${random_pet.server[count.index].id}\n"
}

output "names" {
  description = "Splat expression [*] collects one attribute from every instance"
  value       = random_pet.server[*].id
}
