terraform {
  required_version = ">= 1.9.0"
}

locals {
  users   = ["alice", "bob", "carol", "dave"]
  servers = [{ name = "a", port = 80 }, { name = "b", port = 443 }]

  upper_list = [for u in local.users : upper(u)]
  long_names = [for u in local.users : u if length(u) > 3]
  index_map  = { for i, u in local.users : u => i }
  ports      = local.servers[*].port # splat expression
  port_map   = { for s in local.servers : s.name => s.port }
  nested     = flatten([for s in local.servers : [for n in [1, 2] : "${s.name}-${n}"]])
  grouped    = { for u in local.users : substr(u, 0, 1) => u... } # "..." groups duplicates
}

output "results" {
  value = {
    upper_list = local.upper_list
    long_names = local.long_names
    index_map  = local.index_map
    ports      = local.ports
    port_map   = local.port_map
    nested     = local.nested
    grouped    = local.grouped
  }
}
