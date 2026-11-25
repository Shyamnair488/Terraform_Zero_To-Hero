terraform {
  required_version = ">= 1.9.0"
}

# No provider needed: only locals + outputs. `terraform apply` just prints the values.
locals {
  name   = "Terraform"
  fruits = ["apple", "banana", "cherry"]
  obj    = { a = 1 }

  # ---- strings ----
  interpolated = "Hello, ${local.name}! You have ${length(local.fruits)} fruits."
  upper        = upper(local.name)
  padded       = format("%s-%03d", "web", 7) # web-007
  replaced     = replace("a-b-c", "-", "_")
  parts        = split(",", "x,y,z")
  joined       = join(" | ", local.fruits)
  heredoc      = <<-EOT
    Indented multi-line text
    Name: ${local.name}
  EOT

  # ---- numbers & collections ----
  biggest  = max(3, 9, 2)
  rounded  = ceil(4.2)
  first    = element(local.fruits, 0)
  wraps    = element(local.fruits, 4) # element() wraps around -> banana
  has      = contains(local.fruits, "apple")
  sliced   = slice(local.fruits, 0, 2)
  merged   = merge({ Env = "dev" }, { Owner = "me" })
  mapped   = zipmap(["a", "b"], [1, 2])
  flat     = flatten([[1, 2], [3], []])
  unique   = distinct([1, 1, 2, 3, 3])
  lookedup = lookup({ a = 1, b = 2 }, "c", 0) # default when key missing

  # ---- networking helpers (very common with VPCs) ----
  subnets = [for i in range(3) : cidrsubnet("10.0.0.0/16", 8, i)]

  # ---- encoding / hashing ----
  as_json = jsonencode({ a = 1, list = [1, 2] })
  hash    = substr(sha256("hello"), 0, 12)

  # ---- type conversion & safe access ----
  to_num   = tonumber("42")
  safe     = try(local.obj.missing, "default-value") # no error if attribute missing
  fallback = coalesce("", "first-non-empty")
  # ---- dates (static input so output is stable) ----
  date = formatdate("YYYY-MM-DD", "2026-11-25T10:00:00Z")
  # ---- path/file helpers ----
  here = path.module
}

output "strings" {
  value = {
    interpolated = local.interpolated
    upper        = local.upper
    padded       = local.padded
    replaced     = local.replaced
    parts        = local.parts
    joined       = local.joined
    heredoc      = local.heredoc
  }
}

output "collections" {
  value = {
    biggest = local.biggest
    rounded = local.rounded
    first   = local.first
    wraps   = local.wraps
    has     = local.has
    sliced  = local.sliced
    merged  = local.merged
    mapped  = local.mapped
    flat    = local.flat
    unique  = local.unique
    lookup  = local.lookedup
  }
}

output "misc" {
  value = {
    subnets  = local.subnets
    as_json  = local.as_json
    hash     = local.hash
    to_num   = local.to_num
    safe     = local.safe
    fallback = local.fallback
    date     = local.date
    here     = local.here
  }
}
