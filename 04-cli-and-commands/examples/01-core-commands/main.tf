terraform {
  required_version = ">= 1.9.0"
  required_providers {
    local = {
      source  = "hashicorp/local"
      version = "~> 2.5"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.6"
    }
  }
}

resource "random_pet" "pet" {
  length = 2
}

resource "local_file" "a" {
  filename = "${path.module}/out/a.txt"
  content  = "A says hi to ${random_pet.pet.id}"
}

resource "local_file" "b" {
  filename = "${path.module}/out/b.txt"
  content  = "B depends on A: ${local_file.a.content_md5}"
}

output "pet" {
  value = random_pet.pet.id
}
