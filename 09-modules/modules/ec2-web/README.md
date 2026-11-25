# Module: `ec2-web`

One Amazon Linux 2023 web server + security group. Reusable across environments.

## Usage
```hcl
module "web" {
  source        = "../../modules/ec2-web"   # or a git URL / registry address with a version
  name          = "shop"
  env           = "dev"
  instance_type = "t3.micro"
}
output "url" { value = module.web.url }
```

## Inputs
| Name | Type | Default | Description |
|---|---|---|---|
| `name` | string | n/a (required) | Base name |
| `env` | string | n/a (required) | `dev`, `staging` or `prod` |
| `instance_type` | string | `t3.micro` | EC2 type |
| `ami_id` | string | `null` | `null` = latest AL2023 |
| `vpc_id` / `subnet_id` | string | `null` | `null` = default VPC / subnet (set both together) |
| `user_data` | string | `null` | bootstrap script (default installs Apache) |
| `http_cidr_blocks` | list(string) | `["0.0.0.0/0"]` | who can reach port 80 |
| `root_volume_size` | number | `null` | defaults to 20 GB in prod, else 8 |
| `tags` | map(string) | `{}` | extra tags |

## Outputs
`instance_id`, `public_ip`, `private_ip`, `security_group_id`, `url`

## Requirements
Terraform >= 1.9, AWS provider >= 5.0, < 7.0

> Tip: generate this table automatically with `terraform-docs markdown table .`
