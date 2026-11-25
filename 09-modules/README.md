# Module 09 - Terraform modules: reusability & best practices

> **Goal:** stop copy-pasting. Use registry modules, write your own, and structure them like a professional.

**Time:** 4 hours | **Cost:** $0 offline; VPC example ~ $0 (NAT off); EC2 example ~ $0.02/h

## Contents
[1. What are modules](#1-what-are-modules) | [2. Registry modules](#2-using-prebuilt-modules-from-the-terraform-registry) | [3. Custom modules](#3-creating-custom-modules) |
[4. Structure & best practices](#4-module-structure-best-practices-and-outputs) | [5. Versioning, sources](#5-module-sources-and-versioning) | [6. Testing](#6-testing-modules) | [7. Exercises](#7-exercises)

## 1. What are modules?

A **module** is simply **a folder of `.tf` files** you can call from another configuration. Every Terraform project is already one:
the folder you run `terraform apply` in is the **root module**; modules it calls are **child modules**.

```mermaid
flowchart TB
    ROOT["Root module<br/>(your main.tf)"] -->|"module 'vpc' {...}"| VPC["child: vpc module"]
    ROOT -->|"module 'web' {...}"| WEB["child: ec2-web module"]
    ROOT -->|"module 'db' {...}"| DB["child: rds module"]
    VPC -- "outputs: vpc_id, subnet_ids" --> ROOT
    ROOT -- "inputs: subnet_id" --> WEB
```

| Without modules | With modules |
|---|---|
| Copy 300 lines per environment | Call the module with 10 lines of inputs |
| Fix a bug in 5 places | Fix it once |
| Everyone invents their own VPC | Everyone uses the approved VPC module |

A module is a function: **variables = parameters, outputs = return values, resources = body.**

## 2. Using prebuilt modules from the Terraform Registry

Browse <https://registry.terraform.io/browse/modules>. Popular: `terraform-aws-modules/vpc/aws`, `.../eks/aws`, `.../rds/aws`, `.../security-group/aws`, `.../s3-bucket/aws`.

```hcl
module "vpc" {
  source  = "terraform-aws-modules/vpc/aws"   # <namespace>/<name>/<provider>
  version = "~> 6.0"                          # pin it!

  name            = "my-vpc"
  cidr            = "10.0.0.0/16"
  azs             = ["us-east-1a", "us-east-1b"]
  public_subnets  = ["10.0.101.0/24", "10.0.102.0/24"]
  private_subnets = ["10.0.1.0/24", "10.0.2.0/24"]
  enable_nat_gateway = true
}

output "vpc_id" { value = module.vpc.vpc_id }       # module.<name>.<output>
```

How to evaluate a registry module: check **verified/partner badge**, download count, last release date, open issues, its **inputs/outputs/resources tabs**, and read the source.

> **Cost alert (from your Project 5):** `enable_nat_gateway = true` creates a NAT gateway (~$0.045/hour + data) and `enable_vpn_gateway = true` a VPN gateway.
> Both bill by the hour. Destroy when done.

Hands-on: [`examples/01-registry-vpc`](examples/01-registry-vpc/) (your Project 5, hardened) -> [Lab 05](../labs/lab-05-registry-module-vpc/)

## 3. Creating custom modules

Steps:
1. Make a folder (`modules/ec2-web/`).
2. Move the resources in; replace hard-coded values with **variables**.
3. Expose what callers need as **outputs**.
4. Call it: `module "x" { source = "./modules/ec2-web" ... }`.
5. `terraform init` (re-run whenever you add or change a module `source`) then `plan`.

```mermaid
flowchart LR
    subgraph Caller["root: main.tf"]
      M["module 'web' {<br/>source = './modules/ec2-web'<br/>name = 'shop'<br/>env = 'prod' }"]
    end
    subgraph Child["modules/ec2-web"]
      V["variables.tf"] --> R["main.tf<br/>(resources)"] --> O["outputs.tf"]
    end
    M --> V
    O --> M
```

Working module in this repo: [`modules/ec2-web`](modules/ec2-web/) - used by [`examples/02-custom-module-aws`](examples/02-custom-module-aws/) (many envs with `for_each`)
and an all-offline one in [`examples/03-custom-module-offline`](examples/03-custom-module-offline/).
Your own [Lab 08](../labs/lab-08-modules-multi-env/) turns your EC2 + S3 + DynamoDB code into a module called three times (dev/staging/prod).

## 4. Module structure, best practices, and outputs

### Standard layout
```
modules/ec2-web/
├── main.tf          # resources
├── variables.tf     # inputs (all with description + type)
├── outputs.tf       # outputs (all with description)
├── versions.tf      # required_version + required_providers (ranges, not exact pins)
├── README.md        # usage, inputs, outputs  (terraform-docs can generate)
├── examples/        # runnable example(s)
└── tests/           # *.tftest.hcl
```

### Best practices checklist
- [x] **Single responsibility** - "vpc", "ec2-web", "rds"; not "everything".
- [x] **Few required inputs, sensible defaults** for the rest.
- [x] Every variable has `type`, `description`, and `validation` where useful.
- [x] **Never** put `provider "aws" {}` configuration inside a reusable module - the caller configures providers (modules declare `required_providers` only).
- [x] **No hard-coded** regions, account IDs, AMIs - use variables / data sources.
- [x] Output **everything callers may need** (ids, arns, endpoints) - you can't reach inside a module from outside.
- [x] **Pin versions**: registry `version = "~> 6.0"`, git `?ref=v1.2.0`.
- [x] Make uniqueness explicit: names must include `var.env`/`var.name` (Lab 08 does `"${var.env}-MyKeyPair"`).
- [x] Prefer `for_each` over `count` for collections; use `optional()` attributes in object variables.
- [x] Keep modules **shallow** (avoid module -> module -> module nesting).
- [x] Document with README + examples, version with git tags (semantic versioning).
- [x] Don't wrap a single resource in a module "just because".

### Outputs - passing data between modules
```hcl
module "network" { source = "./modules/vpc" }
module "app" {
  source    = "./modules/ec2-web"
  subnet_id = module.network.public_subnet_ids[0]      # output of one -> input of another
  vpc_id    = module.network.vpc_id
}
```
Module outputs from `count`/`for_each` calls: `module.web["dev"].url` or `{ for k, m in module.web : k => m.url }`.

### Passing providers (multi-region)
```hcl
module "west" {
  source    = "./modules/ec2-web"
  providers = { aws = aws.west }
}
```

## 5. Module sources and versioning

| Source | Example |
|---|---|
| Local path | `source = "./modules/ec2-web"` |
| Terraform Registry | `source = "terraform-aws-modules/vpc/aws"` + `version = "~> 6.0"` |
| GitHub | `source = "github.com/org/repo//modules/ec2-web?ref=v1.2.0"` |
| Git (any) | `source = "git::https://example.com/repo.git?ref=v1.2.0"` |
| S3 / GCS bucket | `source = "s3::https://s3.amazonaws.com/bucket/vpc.zip"` |
| Private registry (HCP) | `source = "app.terraform.io/my-org/vpc/aws"` |

`terraform init -upgrade` re-resolves versions; `terraform get -update` refreshes modules only.

## 6. Testing modules
```bash
terraform fmt -check && terraform validate     # static
terraform test                                  # native tests (see examples/03-custom-module-offline/modules/site/tests)
tflint ; checkov -d .                           # lint + security
```
Use `command = plan` for fast unit-style tests and `mock_provider "aws" {}` to test without credentials.

## 7. Exercises
1. Add an `instance_count` variable to `ec2-web` using `count`; output the list of IPs.
2. Add a `validation` rejecting instance types not starting with `t3.`.
3. Call the registry **security-group** module and attach it to the EC2 module instead of the built-in SG.
4. In `.terraform/modules/`, find the line in the VPC module where the NAT gateway is created. What argument turns it on?

<details><summary>Hints</summary>

1. Replace `aws_instance.this` with `count`, output `aws_instance.this[*].public_ip`. Mind the `[0]` references.
2. `condition = startswith(var.instance_type, "t3.")`
4. `enable_nat_gateway` controls `aws_nat_gateway` via `count`/`for_each`.
</details>

**Next:** [Module 10 - Projects](../10-projects/README.md)
