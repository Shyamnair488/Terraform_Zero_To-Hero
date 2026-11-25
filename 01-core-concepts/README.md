# Module 01 - Core Concepts

> **Goal:** understand *what* Terraform is, *why* Infrastructure as Code exists, how it compares to other tools,
> and get a working setup on your laptop and on AWS EC2.

**Time:** 2-3 hours | **Cost:** $0 (EC2 workstation optional, ~ $0.02/h)

---

## Table of contents
1. [What is Terraform? (definition)](#1-what-is-terraform)
2. [History timeline](#2-history-timeline)
3. [Current trends & news](#3-current-trends--news-as-of-nov-2026)
4. [Infrastructure as Code - why it matters](#4-infrastructure-as-code---why-it-matters)
5. [Setup - local machine & AWS EC2](#5-setup---local-machine--aws-ec2)
6. [Terraform vs Ansible](#6-terraform-vs-ansible)
7. [Terraform vs CloudFormation](#7-terraform-vs-cloudformation)
8. [Hands-on](#8-hands-on) | [Quiz](#9-check-yourself)

---

## 1. What is Terraform?

**Terraform** is an open-source-style (now source-available) **Infrastructure as Code** tool made by HashiCorp (now part of IBM).
You **describe** the infrastructure you want in text files written in **HCL** (HashiCorp Configuration Language),
and Terraform figures out **what API calls** are needed to make reality match your description.

Key ideas - memorise these five:

| Idea | One-line meaning |
|------|------------------|
| **Declarative** | You say *what* you want ("3 servers"), not *how* to click/script it. |
| **Provider-based** | Plugins (AWS, Azure, GCP, Kubernetes, GitHub, Datadog...) teach Terraform each platform's API. |
| **State** | A file remembering what Terraform created, so it can compute the *difference* next time. |
| **Plan before apply** | You always preview changes before anything is touched. |
| **Dependency graph** | Terraform orders and parallelises creation automatically. |

```mermaid
flowchart LR
    A["You write<br/>.tf files (HCL)"] --> B["Terraform Core<br/>(reads config + state)"]
    B -->|"plugin (gRPC)"| C["Providers<br/>aws / google / azurerm / k8s"]
    C -->|"REST APIs"| D[("Real infrastructure<br/>EC2, VPC, S3, EKS ...")]
    B <--> E[("State file<br/>terraform.tfstate")]
```

### Terraform in 20 seconds (declarative vs imperative)

| Imperative (script) | Declarative (Terraform) |
|---|---|
| `aws ec2 run-instances ...` x3 | `count = 3` |
| Running it twice creates **6** servers | Running it twice still leaves **3** servers (idempotent) |
| You write the order | Terraform builds the dependency graph |

---

## 2. History timeline

```mermaid
timeline
    title Terraform through the years
    2011 : AWS CloudFormation launches (first major cloud IaC)
    2012 : HashiCorp founded by Mitchell Hashimoto and Armon Dadgar
    2014 : Terraform 0.1 released (July)
    2017 : Terraform Registry (providers and modules)
    2019 : Terraform 0.12 - HCL2, real types, for_each, for expressions
    2021 : Terraform 1.0 - stability promise
    2023 : License changes to BSL (Aug) - OpenTofu fork starts under Linux Foundation
    2024 : 1.10 - ephemeral values and S3 native locking, IBM announces HashiCorp acquisition
    2025 : IBM completes acquisition (Feb), 1.11 write-only attributes, Stacks GA, 1.14 adds actions
    2026 : 1.15 - 1.17 line, HCP Terraform + Infragraph preview
```

Why it mattered: before Terraform, each cloud had its own tool (CloudFormation, ARM templates, Deployment Manager).
Terraform gave **one workflow for every provider**.

---

## 3. Current trends & news (as of Nov 2026)

> These move fast - always verify at <https://github.com/hashicorp/terraform/releases> and the
> [HashiCorp blog](https://www.hashicorp.com/blog/products/terraform).

* **Versions:** Terraform is on the **1.17.x** line (Nov 2026). The 1.x series keeps a backward-compatibility promise, so
  the code in this repo (`required_version = ">= 1.9"`) works on current releases.
* **Ownership & license:** HashiCorp is part of **IBM** (acquisition completed 2025). Terraform is under the
  **Business Source License (BSL)** - free for normal use, restricted for companies that sell a competing product.
* **OpenTofu:** the Linux-Foundation, MPL-licensed fork (CLI is `tofu`). Same HCL; most examples here run on both.
  Choose Terraform if you use HCP Terraform / Stacks / Sentinel; OpenTofu is attractive if you need a fully open-source license.
* **State locking without DynamoDB:** since **1.10/1.11** the S3 backend supports **native locking** (`use_lockfile = true`);
  DynamoDB locking is **deprecated**. [Module 06](../06-state-and-backends/README.md) teaches both.
* **Ephemeral resources & write-only attributes** (1.10 / 1.11): keep secrets out of state.
* **Terraform Stacks** (HCP Terraform): manage many configurations/environments as one unit.
* **`terraform test`, `import` blocks, `moved` blocks, `removed` blocks, `terraform query/search`:** safer refactors and bulk import.
* **AI + platform engineering:** HCP Terraform pushes policy-as-code, drift detection, an MCP server for AI assistants,
  and a new `tfctl` CLI. Treat AI-generated Terraform like any other code: *review the plan*.
* **AWS provider 6.x** and **EKS module v21** are current; many older blog posts still show v5 / v20 syntax
  (e.g. `cluster_name` is now `name`) - see [EKS project](../10-projects/05-eks-platform/README.md).

---

## 4. Infrastructure as Code - why it matters

| Problem with clicking in the console | How IaC fixes it |
|---|---|
| "Who changed the security group?" | Every change is a **git commit + PR review** |
| Dev, staging and prod drift apart | Same code, different variables -> **identical environments** |
| Disaster recovery takes days | `terraform apply` rebuilds from code in minutes |
| Knowledge lives in one person's head | The code **is** the documentation |
| Forgotten test servers burn money | `terraform destroy` removes everything it created |
| Slow, manual onboarding | New environments are a PR away |

```mermaid
flowchart LR
    Dev["Engineer"] -->|git push| Repo[("Git repo")]
    Repo -->|pull request| Review{"Peer review<br/>+ terraform plan"}
    Review -->|merge| CI["CI/CD pipeline<br/>terraform apply"]
    CI --> Cloud[("Cloud")]
```

Benefits: **speed, consistency, repeatability, auditability, cost control, collaboration.**

---

## 5. Setup - local machine & AWS EC2

### 5.1 Local machine (Linux / macOS / Windows)

| OS | Command |
|----|---------|
| macOS | `brew tap hashicorp/tap && brew install hashicorp/tap/terraform` |
| Windows | `winget install Hashicorp.Terraform` |
| Ubuntu | add HashiCorp apt repo, `sudo apt install terraform` |
| Amazon Linux / RHEL | `sudo yum-config-manager --add-repo https://rpm.releases.hashicorp.com/AmazonLinux/hashicorp.repo && sudo yum install terraform` |
| Any (version manager) | [`tfenv`](https://github.com/tfutils/tfenv) / [`tenv`](https://github.com/tofuutils/tenv) |

One-shot scripts: [`scripts/`](../scripts). Then verify:

```bash
terraform version
terraform -install-autocomplete   # tab completion (restart shell)
```

Recommended tools: **VS Code + HashiCorp Terraform extension**, `tflint`, `terraform-docs`, `checkov` (security scan), `pre-commit` (config included in repo root).

### 5.2 AWS account and credentials (the handwritten *AWS* note)

1. Create an AWS account and **enable MFA on the root user**. Never use root for daily work.
2. Create a **budget alert** (Billing -> Budgets -> $5) so mistakes can't surprise you.
3. Create an IAM user / IAM Identity Center user with the permissions you need
   (`AdministratorAccess` in a *sandbox* account is fine for learning).
4. Install the AWS CLI and run `aws configure` (or `aws configure sso`).
5. Verify: `aws sts get-caller-identity`.

How Terraform finds credentials (in this order): provider block args -> `AWS_ACCESS_KEY_ID`/`AWS_SECRET_ACCESS_KEY` env vars ->
shared credentials file / `AWS_PROFILE` -> SSO -> EC2/ECS instance role.

```mermaid
flowchart TD
    You["Your laptop<br/>aws configure"] --> TF["terraform plan/apply"]
    Role["EC2 instance role<br/>(workstation)"] --> TF
    CI["GitHub Actions OIDC role"] --> TF
    TF --> AWS[("AWS APIs")]
```

### 5.3 Setup on AWS EC2 (a Terraform workstation in the cloud)

Use the Terraform code in [`aws-ec2-workstation/`](aws-ec2-workstation/) - Terraform builds the machine you will use to run Terraform.

*Manual way:* launch Amazon Linux 2023 `t3.small`, attach an IAM role, connect with SSM or SSH, then:

```bash
sudo yum install -y yum-utils git
sudo yum-config-manager --add-repo https://rpm.releases.hashicorp.com/AmazonLinux/hashicorp.repo
sudo yum -y install terraform
terraform version
```

> Why EC2? Consistent Linux environment, fast network to AWS, credentials from an IAM role, and your laptop can stay clean.

---

## 6. Terraform vs Ansible

| | **Terraform** | **Ansible** |
|---|---|---|
| Purpose | **Provision** infrastructure (servers, networks, DBs) | **Configure** software on machines (packages, files, services) |
| Style | Declarative (desired end state) | Mostly procedural tasks (YAML playbooks), many modules are idempotent |
| State | Keeps a **state file** | Stateless (re-checks each run) |
| Connection | Cloud APIs | SSH / WinRM to hosts |
| Typical use | "Create VPC + 3 EC2 + RDS" | "Install nginx, copy config, restart service" |
| Immutable vs mutable | Favors immutable (replace) | Favors mutable (change in place) |

**Best together:** Terraform creates the servers -> Ansible configures them
(see [project 07](../10-projects/07-terraform-ansible/README.md)).

## 7. Terraform vs CloudFormation

| | **Terraform** | **AWS CloudFormation** |
|---|---|---|
| Clouds | **Multi-cloud** + SaaS (GitHub, Datadog, K8s...) | AWS only |
| Language | HCL (concise, readable) | JSON / YAML (verbose) |
| State | You manage it (S3, HCP) | AWS manages it (stacks) |
| Preview | `terraform plan` | Change sets |
| Modularity | Modules + Registry | Nested stacks / modules |
| New AWS features | Slight delay (provider update) | Often day-one (not always) |
| Rollback | Re-apply previous code (no auto rollback) | Automatic rollback on failure |
| Cost | Free CLI (HCP paid) | Free (pay for resources) |
| Drift detection | `plan`/`refresh` | Built-in drift detection |

Pick **CloudFormation** if you are 100% AWS and want AWS-managed state/rollback.
Pick **Terraform** for multi-cloud, a rich module ecosystem, and one tool across your whole platform.

> Quick comparison with **Pulumi / CDK / Crossplane / OpenTofu** is in [`docs/glossary.md`](../docs/glossary.md).

---

## 8. Hands-on

| Lab | Folder | Cost |
|---|---|---|
| First config (random + local file) | [`00-first-config`](00-first-config/) | $0 |
| Your Day-1 S3 + EC2 test (fixed) | [`../labs/lab-00-day1-s3-ec2`](../labs/lab-00-day1-s3-ec2/) | ~$0 (free tier) |
| Terraform workstation on EC2 | [`aws-ec2-workstation`](aws-ec2-workstation/) | ~$0.02/h |

## 9. Check yourself
1. What is the difference between *declarative* and *imperative* infrastructure code?
2. Why does Terraform need a state file?
3. Name two reasons to choose Terraform over CloudFormation, and one reason not to.
4. Terraform and Ansible - which one would you use to install nginx on an existing server? Why?
5. What did the 2023 license change cause?

<details><summary>Answers</summary>

1. Declarative = describe the end result; imperative = list the steps.
2. It maps your code to real resource IDs and records attributes so Terraform can compute diffs.
3. Multi-cloud + modules/registry; AWS-managed state/rollback is a reason to prefer CloudFormation.
4. Ansible (configuration management); Terraform would be used to create the server.
5. The BSL license and the OpenTofu fork.
</details>

**Next:** [Module 02 - HCL in depth](../02-hcl-in-depth/README.md)
