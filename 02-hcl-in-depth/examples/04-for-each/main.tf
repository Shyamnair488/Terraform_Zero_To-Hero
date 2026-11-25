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

# for_each over a MAP of objects - each.key / each.value
variable "users" {
  type = map(object({
    role  = string
    admin = bool
  }))
  default = {
    alice = { role = "developer", admin = false }
    bob   = { role = "sre", admin = true }
    carol = { role = "analyst", admin = false }
  }
}

resource "local_file" "user" {
  for_each = var.users
  filename = "${path.module}/out/${each.key}.txt"
  content  = "user=${each.key}\nrole=${each.value.role}\nadmin=${each.value.admin}\n"
}

# for_each over a SET of strings (each.key == each.value)
resource "random_pet" "env" {
  for_each = toset(["dev", "staging", "prod"])
  prefix   = each.key
}

output "files" {
  value = { for name, f in local_file.user : name => f.filename }
}

output "pets" {
  value = { for env, p in random_pet.env : env => p.id }
}
