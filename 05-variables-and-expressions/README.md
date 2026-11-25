# Module 05 - Terraform variables & expressions

> **Goal:** make configurations reusable and dynamic with input variables, outputs, locals, conditionals and dynamic blocks.

**Time:** 3-4 hours | **Cost:** $0 (dynamic-block lab uses a free security group)

## Contents
[1. The three kinds of values](#1-the-three-kinds-of-values) | [2. Input variables](#2-input-variables) | [3. Outputs](#3-output-variables) |
[4. Locals](#4-local-variables) | [5. Dynamic blocks](#5-dynamic-blocks) | [6. Conditionals](#6-conditional-expressions) | [7. count / for_each](#7-count-and-for_each-with-variables) | [8. Exercises](#8-exercises)

## 1. The three kinds of values
```mermaid
flowchart LR
    IN["INPUT variables<br/>variable {}<br/>(parameters)"] --> MOD["Your configuration<br/>or module"]
    LOC["LOCALS<br/>locals {}<br/>(internal helpers)"] --> MOD
    MOD --> OUT["OUTPUTS<br/>output {}<br/>(return values)"]
```
Think of a module as a **function**: variables = arguments, locals = temporary variables, outputs = return values.

| | `variable` | `locals` | `output` |
|---|---|---|---|
| Set from outside? | yes | no | n/a |
| Read as | `var.x` | `local.x` | `terraform output x` / `module.m.x` |
| Purpose | parameterise | avoid repetition | expose results |

## 2. Input variables
```hcl
variable "instance_type" {
  description = "EC2 size"        # shown in docs and prompts
  type        = string            # string | number | bool | list | set | map | object | tuple
  default     = "t3.micro"        # without a default the variable is REQUIRED (Terraform will prompt)
  sensitive   = false             # true hides the value in CLI output
  nullable    = false             # reject null
  validation {
    condition     = can(regex("^t3\\.", var.instance_type))
    error_message = "Only t3 instances are allowed."
  }
}
```
### Ways to set a value (highest priority wins)
```mermaid
flowchart TB
    A["1. -var / -var-file on the CLI  (wins)"] --> B["2. *.auto.tfvars (alphabetical)"]
    B --> C["3. terraform.tfvars"]
    C --> D["4. TF_VAR_name environment variable"]
    D --> E["5. default in the variable block"]
    E --> F["6. interactive prompt"]
```
```bash
terraform apply -var 'instance_type=t3.small'
terraform apply -var-file=prod.tfvars
export TF_VAR_instance_type=t3.small
```
> **Sensitive != secret-safe.** `sensitive = true` only hides values in the terminal. They are still written **in plain text to the state file**.
> Protect state ([Module 06](../06-state-and-backends/README.md)) and prefer AWS Secrets Manager / SSM + ephemeral values.

Hands-on: [`examples/01-input-variables`](examples/01-input-variables/) | Your [Lab 01](../labs/lab-01-ec2-user-data/) (`aws_instance_type`, `aws_ami`).

## 3. Output variables
```hcl
output "public_ip" {
  description = "Public IP of the web server"
  value       = aws_instance.web.public_ip
  sensitive   = false
}
```
```bash
terraform output                 # all
terraform output -raw public_ip  # script-friendly
terraform output -json           # for jq / CI
```
Structured outputs (like your Lab 01 `ec2_output`) bundle several values in one map. With `count` use the splat: `aws_instance.web[*].id`;
with `for_each` use a `for` expression: `{ for k, v in aws_instance.web : k => v.public_ip }`.

## 4. Local variables
```hcl
locals {
  name_prefix = "${var.project}-${var.env}"
  common_tags = { Project = var.project, Environment = var.env }
}
resource "aws_s3_bucket" "b" {
  bucket = "${local.name_prefix}-assets"
  tags   = local.common_tags
}
```
Use locals to **name** an expression you repeat, or to compute derived values. Don't use them for things users should configure (that's a variable).
Hands-on: [`examples/02-outputs-and-locals`](examples/02-outputs-and-locals/)

## 5. Dynamic blocks
A `dynamic` block **generates repeated nested blocks** from a collection:
```hcl
dynamic "ingress" {
  for_each = var.ingress_rules          # list or map
  content {
    from_port   = ingress.value.port    # <block name>.value / .key
    to_port     = ingress.value.port
    protocol    = "tcp"
    cidr_blocks = [ingress.value.cidr]
  }
}
```
**Optional block** trick: `for_each = var.enabled ? [1] : []`.
Hands-on: [`examples/03-dynamic-blocks`](examples/03-dynamic-blocks/) (Villa Haven project uses this too).

## 6. Conditional expressions
```hcl
volume_size = var.env == "prod" ? 12 : 8                  # from your Lab 03
count       = var.create_eip ? 1 : 0                      # optional resource
name        = var.name != "" ? var.name : "default-name"
```
Combine with `coalesce`, `try`, `can` for defaults and safe lookups.

## 7. count and for_each with variables
```hcl
variable "instance_count" { type = number  default = 3 }               # Lab 02  -> count
variable "aws_instance_type" { type = list(string) default = ["t3.micro","t3.small"] }  # Lab 04 -> for_each = toset(...)
```
Do the labs: [Lab 02 (count)](../labs/lab-02-count/), [Lab 03 (conditional)](../labs/lab-03-conditional-expression/), [Lab 04 (for_each)](../labs/lab-04-for-each/).

## 8. Exercises
1. Add a `validation` that forces `replicas` to be between 1 and 10.
2. Add a variable of type `map(object({ cpu = number, ram = number }))` and loop over it with `for_each`.
3. Why can't you write `count = length(aws_instance.web)` on the same resource? (hint: cycle)
4. Mark an output `sensitive` and read it with `terraform output -raw`.

<details><summary>Answers</summary>

1. `condition = var.replicas >= 1 && var.replicas <= 10`
3. A resource can't depend on itself - `count` must be known before the resource's instances exist.
</details>

**Next:** [Module 06 - State & backends](../06-state-and-backends/README.md)
