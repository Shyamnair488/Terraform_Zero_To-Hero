# Module 08 - Workspaces & environment management

> **Goal:** run the same code for **dev, staging and prod** with separate state, and know the trade-offs of each approach.

**Time:** 2-3 hours | **Cost:** $0 (AWS lab ~ $0.01/h per instance)

## 1. What are workspaces?

A **workspace** is a named, separate **state** for the *same* configuration. Every folder starts with one workspace called `default`.

```mermaid
flowchart TB
    CODE["Same .tf code"] --> W1["workspace: dev<br/>state A"]
    CODE --> W2["workspace: staging<br/>state B"]
    CODE --> W3["workspace: prod<br/>state C"]
    W1 --> R1[("dev resources")]
    W2 --> R2[("staging resources")]
    W3 --> R3[("prod resources")]
```

Where states live:

| Backend | Location |
|---|---|
| local | `terraform.tfstate.d/<workspace>/terraform.tfstate` |
| S3 | `env:/<workspace>/<key>` (prefix configurable with `workspace_key_prefix`) |
| HCP Terraform | a "workspace" is a much richer object (variables, runs, permissions) - same word, bigger concept |

## 2. Creating & switching workspaces

| Command | Meaning |
|---|---|
| `terraform workspace show` | current workspace |
| `terraform workspace list` | all, `*` = current |
| `terraform workspace new dev` | create **and switch** |
| `terraform workspace select dev` | switch (create with `-or-create`) |
| `terraform workspace delete dev` | delete (must be empty and not current) |

In code, `terraform.workspace` returns the name:
```hcl
locals {
  instance_type = { dev = "t3.micro", staging = "t3.small", prod = "m5.large" }
}
resource "aws_instance" "web" {
  instance_type = local.instance_type[terraform.workspace]
  tags          = { Name = "web-${terraform.workspace}", Environment = terraform.workspace }
}
```
Hands-on: [`examples/01-workspaces-local`](examples/01-workspaces-local/) and your AWS version [Lab 07](../labs/lab-07-workspaces/).

## 3. Managing multiple environments (dev / staging / prod)

### Approach comparison

| Approach | How | Pros | Cons |
|---|---|---|---|
| **Workspaces + tfvars** | one folder, `workspace select X`, `-var-file=X.tfvars` | tiny, DRY | same backend & credentials for all envs; easy to apply to the wrong workspace; one code version for all |
| **Directory per environment** | `envs/dev`, `envs/prod` each call shared modules | clear separation, different versions/backends per env, easy code review | some repetition (solve with modules) |
| **Separate AWS accounts** (+ either approach) | one account per env | strongest isolation (blast radius, IAM, billing) | more setup |
| **Terragrunt / Stacks** | orchestrate many roots | DRY at scale | extra tool / HCP feature |
| **Git branches per environment** | `dev` / `main` branches | PR promotion flow | drift between branches |

Recommended for real teams: **directory-per-environment + shared modules + separate accounts**. Workspaces are best for **short-lived copies** (feature branches, ephemeral test environments).

```
infrastructure/
├── modules/            # reusable building blocks (vpc, ec2, rds)
│   └── ec2-app/
└── envs/
    ├── dev/      main.tf  backend.tf  terraform.tfvars
    ├── staging/  main.tf  backend.tf  terraform.tfvars
    └── prod/     main.tf  backend.tf  terraform.tfvars
```
You built this exact idea in your [Lab 08](../labs/lab-08-modules-multi-env/) (`module "dev-infr"`, `"staging-infr"`, `"prod-infr"` from one `infra-app` module).

### Workspaces + Git branches (your Project 7 note)

```mermaid
gitGraph
    commit id: "main = prod config"
    branch dev
    checkout dev
    commit id: "feature: add S3"
    commit id: "terraform workspace select dev && apply"
    checkout main
    merge dev id: "PR approved -> select prod && apply"
```
Workflow:
```bash
git switch -c feature/add-s3          # 1. branch
terraform workspace select dev        # 2. dev workspace
terraform plan -var-file=envs/dev.tfvars && terraform apply -var-file=envs/dev.tfvars
git push && open a PR                 # 3. review the plan in the PR
terraform workspace select prod       # 4. after merge, CI applies to prod
```
Hands-on: [`examples/02-tfvars-per-environment`](examples/02-tfvars-per-environment/)

### Safety tips
* Show the workspace in your shell prompt, and print `terraform workspace show` at the top of every script (your `deploy.ps1` does this).
* Make resource names include the workspace/env (`"${var.env}-MyKeyPair"`) so environments never collide - Lab 08 does this.
* Add `prevent_destroy` on prod data stores.
* In CI, **derive** workspace and tfvars from the same variable, never type them twice.

## 4. Exercises
1. Create three workspaces and apply. Where are the three state files stored?
2. Delete the `dev` workspace while it still has resources. What does Terraform say? Why?
3. What breaks if two environments share one workspace?
4. Why do many teams avoid workspaces for **prod vs non-prod**?

<details><summary>Answers</summary>

1. `terraform.tfstate.d/<name>/terraform.tfstate`
2. It refuses (`workspace is not empty`) so you don't orphan live resources.
3. Their resources are tracked in one state; a destroy or change in one hits the other.
4. Same credentials/backend/code version - one typo can touch prod; separate folders/accounts isolate risk better.
</details>

**Next:** [Module 09 - Modules](../09-modules/README.md)
