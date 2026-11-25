# Terraform cheat sheet

## Daily commands
```bash
terraform init [-upgrade] [-reconfigure] [-backend-config=FILE]
terraform fmt -recursive            terraform validate
terraform plan [-out=tfplan] [-var k=v] [-var-file=F] [-target=ADDR] [-refresh-only] [-destroy]
terraform apply [tfplan] [-auto-approve] [-replace=ADDR]
terraform destroy [-target=ADDR]
terraform output [-raw|-json] [name]
terraform show [tfplan]             terraform console
terraform graph | dot -Tpng > g.png
terraform providers                 terraform version
```
## State & workspaces
```bash
terraform state list | show ADDR | mv A B | rm ADDR | pull | push
terraform force-unlock LOCK_ID
terraform workspace show | list | new X | select X | delete X
terraform import ADDR ID           # or an `import {}` block + plan -generate-config-out=gen.tf
```
## Syntax at a glance
```hcl
terraform { required_version = ">= 1.9"  required_providers { aws = { source = "hashicorp/aws" version = "~> 6.0" } } backend "s3" {} }
provider "aws" { region = "us-east-1"  alias = "west" }
resource "aws_instance" "web" { for_each = toset(var.names)  provider = aws.west  depends_on = [x]  lifecycle { prevent_destroy = true } }
data     "aws_ami" "al2023" { most_recent = true  owners = ["amazon"] }
variable "env" { type = string default = "dev" description = "..." sensitive = false validation { condition = ... error_message = "..." } }
locals   { name = "${var.env}-app" }
output   "ip" { value = aws_instance.web.public_ip  sensitive = false }
module   "vpc" { source = "terraform-aws-modules/vpc/aws"  version = "~> 6.0" }
moved    { from = a.b  to = a.c }
import   { to = aws_s3_bucket.x  id = "bucket" }
check    "health" { assert { condition = ...  error_message = "..." } }
```
## References
| Expression | Meaning |
|---|---|
| `var.x` `local.x` `module.m.out` `data.t.n.attr` `t.n.attr` | values |
| `count.index` `each.key` `each.value` | loop vars |
| `terraform.workspace` `path.module` `path.root` | context |
| `x[*].id` / `[for i in x : i.id]` | splat / for |
| `cond ? a : b` | conditional |
| `<<-EOT ... EOT` | heredoc |
| `"${a}-${b}"` | interpolation |

## Functions you'll use weekly
`length lookup merge concat flatten distinct toset tolist tomap zipmap keys values contains element slice range`
`format join split replace upper lower trimspace substr regex`
`file templatefile jsonencode jsondecode yamlencode base64encode`
`cidrsubnet cidrhost coalesce try can one tonumber tostring`

## Version constraints
`= 1.2.3` exact | `>= 1.2` | `~> 1.2` (>=1.2,<2.0) | `~> 1.2.3` (>=1.2.3,<1.3.0) | `>= 1.0, < 2.0`

## Environment variables
`TF_LOG=DEBUG` `TF_LOG_PATH=f.log` `TF_VAR_name=value` `TF_WORKSPACE=dev` `TF_IN_AUTOMATION=true` `TF_INPUT=0` `TF_CLI_ARGS_plan="-parallelism=20"` `AWS_PROFILE` `AWS_REGION`

## Plan symbols
`+` create | `-` destroy | `~` update in place | `-/+` replace | `<=` read data source

## Files
| File | Commit? |
|---|---|
| `*.tf`, `.terraform.lock.hcl` | yes |
| `terraform.tfstate*`, `.terraform/`, `*.tfvars` with secrets, `*.pem` | **never** |
