# Module 02 - Terraform HCL (HashiCorp Configuration Language) in depth

> **Goal:** read and write any `.tf` file confidently: blocks, arguments, attributes, expressions, functions, loops and conditionals.

**Time:** 4-5 hours | **Cost:** $0 (all examples run offline with the `random`/`local` providers)

## Contents
1. [Basic syntax](#1-basic-syntax-blocks-arguments-attributes) 2. [Types of blocks](#2-types-of-blocks) 3. [Expressions](#3-expressions)
4. [Functions](#4-built-in-functions) 5. [String interpolation](#5-string-interpolation--templates) 6. [Loops: count / for_each / for](#6-loops)
7. [Conditionals](#7-conditional-expressions) 8. [Data types](#8-data-types) 9. [Files & style](#9-file-layout--style) 10. [Exercises](#10-exercises)

---

## 1. Basic syntax: blocks, arguments, attributes

```hcl
resource "aws_instance" "web" {        # BLOCK:  <type> "<label1>" "<label2>" { body }
  ami           = "ami-123"            # ARGUMENT: name = expression   (you SET it)
  instance_type = "t3.micro"

  root_block_device {                  # NESTED BLOCK (no "=")
    volume_size = 20
  }
  tags = { Name = "web" }              # argument whose value is a map
}

output "ip" {
  value = aws_instance.web.public_ip   # ATTRIBUTE reference: <type>.<name>.<attribute>  (you READ it)
}
```

| Term | Meaning | Example |
|---|---|---|
| **Block** | A container with a *type*, optional *labels*, and a `{ body }` | `resource "aws_instance" "web" { }` |
| **Argument** | `name = value` assigned inside a block | `instance_type = "t3.micro"` |
| **Attribute** | A value you **read** from a resource/data (often computed by the cloud after creation) | `aws_instance.web.public_ip` |
| **Nested block** | A block inside a block (repeatable, no `=`) | `ingress { ... }` |
| **Identifier** | Names: letters, digits, `_`, `-` | `my_bucket` |
| **Comment** | `# one line`, `// one line`, `/* multi-line */` | |

Files: Terraform loads **every `*.tf` file in a folder together** (alphabetical order doesn't matter). `*.tf.json` also works.

```mermaid
flowchart LR
    subgraph Folder["one folder = one module"]
      a[main.tf]
      b[variables.tf]
      c[outputs.tf]
      d[providers.tf]
    end
    Folder --> M["Terraform merges them into ONE configuration"]
```

## 2. Types of blocks

| Block | Purpose | Minimal example |
|---|---|---|
| `terraform` | Settings: required Terraform/provider versions, backend | `terraform { required_version = ">= 1.9" }` |
| `provider` | Configure a plugin (region, credentials, alias) | `provider "aws" { region = "us-east-1" }` |
| `resource` | **Create/manage** infrastructure | `resource "aws_s3_bucket" "b" { bucket = "x" }` |
| `data` | **Read** existing things (no creation) | `data "aws_vpc" "default" { default = true }` |
| `variable` | Input parameter | `variable "env" { type = string }` |
| `output` | Value to print/export | `output "id" { value = aws_instance.web.id }` |
| `locals` | Reusable named expressions | `locals { name = "${var.env}-app" }` |
| `module` | Call a reusable folder of code | `module "vpc" { source = "./modules/vpc" }` |
| `moved` / `import` / `removed` | Refactor, adopt or forget resources safely | see [Module 04](../04-cli-and-commands/README.md) |
| `check` | Continuous health assertions | `check "health" { assert { condition = ... error_message = "..." } }` |

Hands-on: [`examples/01-syntax-and-blocks`](examples/01-syntax-and-blocks/)

### Resource vs data source

```hcl
data "aws_ami" "al2023" { most_recent = true  owners = ["amazon"] ... }   # READ-ONLY lookup
resource "aws_instance" "web" { ami = data.aws_ami.al2023.id }            # CREATES something
```

### References cheat sheet
| You write | Refers to |
|---|---|
| `var.name` | input variable |
| `local.name` | local value |
| `aws_instance.web.id` | attribute of a resource |
| `aws_instance.web[0].id` / `["key"]` | one instance of count / for_each |
| `data.aws_vpc.default.id` | data source |
| `module.vpc.vpc_id` | module output |
| `path.module`, `path.root`, `path.cwd` | filesystem paths |
| `terraform.workspace` | current workspace name |
| `each.key`, `each.value`, `count.index` | loop variables |

## 3. Expressions

Anything on the right side of `=` is an expression: literals (`"text"`, `5`, `true`), references, operators
(`+ - * / % == != < > && || !`), function calls, conditionals, `for` expressions, splat.

Hands-on: [`examples/02-expressions-and-functions`](examples/02-expressions-and-functions/)

## 4. Built-in functions

Try them live with `terraform console`.

| Category | Common functions |
|---|---|
| String | `upper lower title trimspace replace split join format substr regex startswith endswith` |
| Numeric | `min max ceil floor abs parseint pow` |
| Collection | `length element index contains slice concat flatten distinct sort reverse keys values merge lookup zipmap setunion setintersection one` |
| Encoding | `jsonencode jsondecode yamlencode base64encode base64decode urlencode` |
| Filesystem | `file templatefile filebase64 fileexists abspath` |
| Hash/Crypto | `md5 sha256 uuid bcrypt` |
| IP network | `cidrsubnet cidrhost cidrnetmask` |
| Date/time | `timestamp formatdate timeadd` |
| Type conversion | `tostring tonumber tobool tolist toset tomap try can coalesce` |

> `timestamp()` changes every run, which causes perpetual diffs - avoid it in resource arguments.

## 5. String interpolation & templates

```hcl
name  = "web-${var.env}-${count.index + 1}"      # interpolation: ${ ... }
list  = "${join(",", var.subnets)}"              # same as join(",", var.subnets) - don't wrap lone expressions
multi = <<-EOT
  Line 1 ${var.env}
  Line 2
EOT
# Template directives
%{ for ip in var.ips ~}
server ${ip}
%{ endfor ~}
```
`templatefile("${path.module}/script.sh", { repo_url = var.repo })` renders a file with `${repo_url}` placeholders - used for user-data
(see [Module 07](../07-provisioners-and-user-data/README.md)). In a template file, write `$${` to output a literal `${`.

## 6. Loops

Terraform has **four** looping tools:

| Tool | Creates resources? | Use for |
|---|---|---|
| `count` | yes | N identical copies, on/off switch |
| `for_each` | yes | one resource per map key / set item |
| `for` expression | no (transforms data) | build lists/maps from other lists/maps |
| `dynamic` block | no (generates nested blocks) | variable number of nested blocks (e.g. `ingress` rules) |

### 6.1 `count`  - [`examples/03-count`](examples/03-count/)
```hcl
resource "aws_instance" "web" {
  count         = 3
  instance_type = "t3.micro"
  tags          = { Name = "web-${count.index + 1}" }   # web-1, web-2, web-3
}
output "ips" { value = aws_instance.web[*].public_ip }  # splat
```
*(This is exactly your Lab 02.)*

### 6.2 `for_each` - [`examples/04-for-each`](examples/04-for-each/)
```hcl
resource "aws_instance" "web" {
  for_each      = toset(["t3.micro", "t3.small"])       # your Lab 04
  instance_type = each.value
  tags          = { Name = "web-${each.key}" }
}
```

![count vs for_each](../docs/assets/count-vs-foreach.gif)

**Rule of thumb:** use `count` for *"N identical things or zero/one"*; use `for_each` whenever items have an identity (names, keys).

### 6.3 `for` expressions & splat - [`examples/06-for-expressions-and-splat`](examples/06-for-expressions-and-splat/)
```hcl
[for s in var.names : upper(s)]                    # list
{for s in var.names : s => length(s)}              # map
[for s in var.names : s if s != "admin"]           # filter
aws_instance.web[*].id                             # splat == [for i in aws_instance.web : i.id]
```

### 6.4 `dynamic` blocks - see [Module 05](../05-variables-and-expressions/README.md#5-dynamic-blocks)

## 7. Conditional expressions

```hcl
instance_type = var.env == "prod" ? "m5.large" : "t3.micro"
count         = var.create_bucket ? 1 : 0          # optional resource
```
Hands-on: [`examples/05-conditionals`](examples/05-conditionals/) and your [Lab 03](../labs/lab-03-conditional-expression/).

## 8. Data types

| Type | Example |
|---|---|
| `string`, `number`, `bool` | `"hi"`, `3.5`, `true` |
| `list(T)` | `["a", "b"]` (ordered, duplicates ok) |
| `set(T)` | `toset(["a","b"])` (unordered, unique) |
| `map(T)` | `{ env = "dev", team = "ops" }` (all values same type) |
| `object({...})` | `{ name = "x", port = 80 }` (fixed keys, mixed types) |
| `tuple([...])` | `["a", 1, true]` |
| `any` | let Terraform infer |
| `null` | "unset" - makes an argument behave as if omitted |

## 9. File layout & style

```
main.tf        # resources
variables.tf   # inputs
outputs.tf     # outputs
providers.tf   # provider config   (or versions.tf / terraform.tf for the terraform{} block)
locals.tf      # locals
```
* Run `terraform fmt -recursive` before every commit (2-space indent, aligned `=`).
* Use `snake_case`; name a resource after its *role* (`aws_instance.web`), not its type (`aws_instance.instance`).
* Every variable/output gets a `description`.

## 10. Exercises
1. In `examples/04-for-each`, add a 4th user and `plan`. How many resources are added?
2. Convert the `count` example to `for_each` using `toset(["web-a","web-b","web-c"])`. Remove the middle name and compare plans.
3. In `terraform console`, produce the list `["10.0.0.0/24","10.0.1.0/24","10.0.2.0/24"]` using `cidrsubnet`.
4. Write a `for` expression that turns `["a","b"]` into `{a = 1, b = 2}` (hint: `zipmap` or `{for i, v in ... : v => i + 1}`).

<details><summary>Answers</summary>

1. 1 file added, so `Plan: 1 to add`.
3. `[for i in range(3) : cidrsubnet("10.0.0.0/16", 8, i)]`
4. `{ for i, v in ["a","b"] : v => i + 1 }`
</details>

**Next:** [Module 03 - Workflow & providers](../03-workflow-and-providers/README.md)
