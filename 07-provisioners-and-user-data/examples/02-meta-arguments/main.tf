# META-ARGUMENTS work on EVERY resource/module: depends_on, count, for_each, provider, lifecycle.
# (From your handwritten note "meta args".)
terraform {
  required_version = ">= 1.9.0"
}

variable "env" {
  type    = string
  default = "dev"
}

resource "terraform_data" "database" {
  input = "db-${var.env}"
}

# depends_on: explicit ordering when there is no reference between resources
resource "terraform_data" "app" {
  depends_on = [terraform_data.database]
  input      = "app-${var.env}"
}

# count / for_each are meta-arguments too
resource "terraform_data" "workers" {
  count = 2
  input = "worker-${count.index}"
}

resource "terraform_data" "queues" {
  for_each = toset(["emails", "orders"])
  input    = "queue-${each.key}"
}

# lifecycle: control how Terraform replaces/destroys
resource "terraform_data" "critical" {
  input = "do-not-delete-me"

  lifecycle {
    prevent_destroy       = false   # set to true: `terraform destroy` errors out (protects prod databases!)
    create_before_destroy = true    # build the new one BEFORE removing the old one (zero downtime)
    ignore_changes        = [input] # ignore edits made outside Terraform (e.g. autoscaling changing a count)

    # precondition: validate assumptions BEFORE creating
    precondition {
      condition     = var.env != "prod" || length(terraform_data.database.input) > 0
      error_message = "prod needs a database."
    }
  }
}

# replace_triggered_by: recreate this when another resource changes
resource "terraform_data" "dependent" {
  input = "restart-when-app-changes"
  lifecycle {
    replace_triggered_by = [terraform_data.app]
  }
}

output "workers" {
  value = terraform_data.workers[*].output
}

output "queues" {
  value = { for k, q in terraform_data.queues : k => q.output }
}
