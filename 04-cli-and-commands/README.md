# Module 04 - Terraform CLI & commands

> **Goal:** be fluent with every everyday command, know the "power tools" (`import`, `state`, `-replace`, `graph`), and debug problems fast.

**Time:** 3-4 hours | **Cost:** $0 (import lab ~ $0)

## Contents
[1. Command map](#1-command-map) | [2. Core commands](#2-core-commands) | [3. Advanced commands](#3-advanced-commands) |
[4. State manipulation](#4-state-manipulation) | [5. Debugging Terraform issues](#5-debugging-terraform-issues) | [6. Exercises](#6-exercises)

## 1. Command map
```mermaid
flowchart TD
    subgraph Main["Main workflow"]
      init --> validate --> plan --> apply --> destroy
    end
    subgraph Code["Code quality"]
      fmt
      validate2[validate]
      test["test"]
    end
    subgraph Inspect["Inspect"]
      show
      output
      graph
      providers
      console
    end
    subgraph State["State surgery"]
      s1["state list/show/mv/rm/pull/push"]
      imp["import"]
      fu["force-unlock"]
    end
```

## 2. Core commands

| Command | What it does | Useful flags |
|---|---|---|
| `terraform init` | Download providers/modules, set up backend | `-upgrade`, `-reconfigure`, `-migrate-state`, `-backend=false` |
| `terraform validate` | Check syntax & internal consistency (offline) | `-json` |
| `terraform fmt` | Rewrite files to canonical style | `-recursive`, `-check`, `-diff` |
| `terraform plan` | Preview changes (read-only) | `-out=FILE`, `-var 'k=v'`, `-var-file=F`, `-target=ADDR`, `-refresh-only`, `-destroy`, `-replace=ADDR`, `-detailed-exitcode` |
| `terraform apply` | Make the changes | `-auto-approve`, `-parallelism=N`, apply a saved plan: `apply tfplan` |
| `terraform destroy` | Delete everything in state (= `apply -destroy`) | `-target=ADDR`, `-auto-approve` |
| `terraform refresh` | Update state from reality (**deprecated**) | use `plan/apply -refresh-only` |
| `terraform output` | Print outputs | `-json`, `-raw` |
| `terraform show` | Show state or a saved plan | `-json` |
| `terraform version` | Terraform + provider versions | |
| `terraform providers` | List providers required | `lock`, `mirror` |
| `terraform console` | REPL to test expressions | |
| `terraform get` | Download modules only | `-update` |
| `terraform test` | Run `.tftest.hcl` tests | |
| `terraform login/logout` | Authenticate to HCP Terraform / registry | |

Exit codes with `plan -detailed-exitcode`: `0` no changes, `1` error, `2` changes present - handy in CI to detect **drift**.

Hands-on: [`examples/01-core-commands`](examples/01-core-commands/)

### `refresh-only`: detect drift safely
Someone edited a resource in the console? `terraform plan -refresh-only` shows the drift; `terraform apply -refresh-only` accepts it into state (no infra changes).

## 3. Advanced commands

### 3.1 `taint` -> `-replace`
`terraform taint aws_instance.web` marks a resource "damaged" so the next apply **destroys and re-creates** it. It is **deprecated**; use:
```bash
terraform apply -replace="aws_instance.web"
```
(Reviewable in the plan, doesn't edit state in advance.) `terraform untaint` undoes an old taint.

### 3.2 `import` - bring existing infrastructure under Terraform
```hcl
import {
  to = aws_s3_bucket.adopted
  id = "my-existing-bucket"
}
```
```bash
terraform plan -generate-config-out=generated.tf   # Terraform writes the resource block for you
terraform apply
```
Legacy CLI: `terraform import aws_s3_bucket.adopted my-existing-bucket`.
Each resource's docs page ends with an **Import** section telling you the ID format.
Hands-on: [`examples/03-import-aws-bucket`](examples/03-import-aws-bucket/)

### 3.3 `graph` - see dependencies
```bash
terraform graph | dot -Tpng > graph.png      # brew/apt install graphviz
```
```mermaid
flowchart LR
    vpc --> subnet --> instance
    vpc --> igw --> rt["route table"] --> assoc["rt association"]
    subnet --> assoc
    sg["security group"] --> instance
    vpc --> sg
    ami[("data.aws_ami")] --> instance
```

### 3.4 `-target`
`terraform apply -target=aws_instance.web` applies one resource (+ its dependencies). Use for emergencies only - it can leave state/config out of sync.

### 3.5 `force-unlock`
If a run crashed and left a lock: `terraform force-unlock <LOCK_ID>` (only when you're sure nobody else is running).

### 3.6 `terraform test`
```hcl
# tests/basic.tftest.hcl
run "creates_file" {
  command = plan
  assert {
    condition     = local_file.note.filename != ""
    error_message = "filename must be set"
  }
}
```

### 3.7 Refactor safely with `moved` and `removed`
```hcl
moved   { from = aws_instance.web  to = aws_instance.app }          # rename without recreating
removed { from = aws_instance.old  lifecycle { destroy = false } }   # stop managing, keep the real resource
```

## 4. State manipulation

| Command | Use |
|---|---|
| `terraform state list` | List tracked resources |
| `terraform state show ADDR` | Attributes of one resource |
| `terraform state mv A B` | Rename/move (also into/out of modules) |
| `terraform state rm ADDR` | Forget a resource (does not delete it) |
| `terraform state pull` / `push` | Download / upload raw state (push is dangerous) |
| `terraform state replace-provider` | Switch provider source address |
| `terraform force-unlock ID` | Remove a stuck lock |

> **Golden rules:** (1) back up first (`terraform state pull > backup.tfstate`), (2) never hand-edit the JSON,
> (3) prefer `moved`/`import`/`removed` blocks over CLI surgery - they go through code review.

Hands-on: [`examples/02-state-and-refactoring`](examples/02-state-and-refactoring/)

## 5. Debugging Terraform issues

### 5.1 Debugging playbook
```mermaid
flowchart TD
    E["Error!"] --> Q1{"Which phase?"}
    Q1 -->|"init"| I["Provider/module download, backend access, version constraints"]
    Q1 -->|"validate"| V["Typo, wrong type, missing argument"]
    Q1 -->|"plan"| P["Bad reference, credentials, data source not found, cycle"]
    Q1 -->|"apply"| A["Cloud API said no: permissions, quota, name taken, dependency order"]
    A --> L["TF_LOG=DEBUG, read the provider API error"]
```

### 5.2 Logging
```bash
export TF_LOG=TRACE            # most verbose; DEBUG is usually enough
export TF_LOG_PATH=./tf.log    # keep terminal clean
export TF_LOG_PROVIDER=DEBUG   # only provider logs
terraform apply
```
PowerShell: `$env:TF_LOG="DEBUG"`. After a crash Terraform writes `crash.log` - attach it to bug reports (check for secrets!).

### 5.3 Common errors & fixes

| Message | Meaning | Fix |
|---|---|---|
| `Error: Reference to undeclared resource/variable` | Typo in a name | Check spelling and `terraform validate` |
| `Error: Unsupported argument` | Argument doesn't exist (often wrong provider/module **version**) | Read the docs for *your* version |
| `Error: Cycle: a, b` | Resources depend on each other | Break the loop (e.g., separate SG rule resources) |
| `Error acquiring the state lock` | Someone else (or a crash) holds the lock | Wait; or `force-unlock` if sure |
| `Error: Invalid for_each argument ... known only after apply` | Keys depend on a not-yet-created resource | Use values known at plan time, or apply in two steps (`-target`) |
| `Provider produced inconsistent result after apply` | Provider bug / eventual consistency | Re-run apply; upgrade provider |
| `No valid credential sources found` | Missing AWS creds | `aws configure`, `aws sts get-caller-identity` |
| `Backend configuration changed` | You edited the backend block | `terraform init -reconfigure` (or `-migrate-state`) |
| `Inconsistent dependency lock file` | Lock file doesn't match config | `terraform init -upgrade` |
| `Error: Resource already exists` | Thing exists outside Terraform | `terraform import` it |

### 5.4 Interactive debugging tools
* `terraform console` - evaluate expressions against real state (`> aws_instance.web.public_ip`).
* `terraform plan -out=tfplan && terraform show -json tfplan | jq` - inspect exactly what will happen.
* `terraform state show ADDR` - what does Terraform *think* the resource looks like?
* `terraform validate -json` - machine-readable errors for CI.
* Linters/scanners: `tflint`, `checkov`, `trivy config .` (security).

Hands-on: [`examples/04-debugging`](examples/04-debugging/)

## 6. Exercises
1. What is the difference between `terraform state rm` and `terraform destroy -target`?
2. You renamed `aws_instance.web` to `aws_instance.app` in code. The plan wants to destroy/create. Give two ways to avoid that.
3. How do you force just one instance to be recreated, without touching state manually?
4. Which flag makes `plan` return exit code 2 when there are changes?

<details><summary>Answers</summary>

1. `state rm` only forgets the resource (cloud object remains); `destroy -target` deletes the real resource.
2. `terraform state mv aws_instance.web aws_instance.app` **or** a `moved { from = ... to = ... }` block.
3. `terraform apply -replace="aws_instance.web"`.
4. `-detailed-exitcode`.
</details>

**Next:** [Module 05 - Variables & expressions](../05-variables-and-expressions/README.md)
