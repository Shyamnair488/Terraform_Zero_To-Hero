# Module 03 - Terraform workflow, execution & providers

> **Goal:** understand exactly what happens during `init`, `plan` and `apply`, and master providers (especially AWS).

**Time:** 3 hours | **Cost:** $0 (AWS deep dive ~ $0)

## 1. The Write -> Plan -> Apply workflow

![workflow](../docs/assets/workflow.gif)

```mermaid
flowchart LR
    W["WRITE<br/>edit .tf files"] --> I["INIT<br/>terraform init"]
    I --> P["PLAN<br/>terraform plan"]
    P -->|looks good| A["APPLY<br/>terraform apply"]
    P -->|surprises| W
    A --> S[("State updated")]
    A -->|done with it| D["DESTROY<br/>terraform destroy"]
```

### What each command really does

| Command | Behind the scenes |
|---|---|
| **`terraform init`** | Creates `.terraform/`, downloads **providers** and **modules**, initialises the **backend**, writes `.terraform.lock.hcl`. Safe to re-run any time. |
| **`terraform plan`** | 1) loads config, 2) loads state, 3) **refreshes** (reads real resources), 4) builds a **dependency graph**, 5) diffs desired vs. actual, 6) prints the change list. **Changes nothing.** |
| **`terraform apply`** | Runs a plan (or uses a saved one), asks for `yes`, walks the graph (in parallel, default 10 at a time), calls provider APIs, and **writes state after each resource**. |

```mermaid
sequenceDiagram
    participant U as You
    participant C as Terraform Core
    participant S as State
    participant P as Provider (aws)
    participant A as AWS API
    U->>C: terraform plan
    C->>S: read last known state
    C->>P: refresh (Read)
    P->>A: DescribeInstances ...
    A-->>P: current reality
    C->>C: diff(config, state, reality)
    C-->>U: + create / ~ update / - destroy
    U->>C: terraform apply
    C->>P: Create/Update/Delete in graph order
    P->>A: RunInstances ...
    C->>S: write new state
```

### Dependencies - implicit vs explicit

```hcl
resource "aws_instance" "web" {
  subnet_id = aws_subnet.public.id        # IMPLICIT: Terraform sees the reference, builds subnet first
  depends_on = [aws_internet_gateway.gw]  # EXPLICIT: only when there is a hidden dependency
}
```
Visualise it: `terraform graph | dot -Tpng > graph.png` (needs Graphviz).

### Lifecycle of a saved plan (the CI/CD pattern)
```bash
terraform plan -out=tfplan     # review in a pull request
terraform apply tfplan         # applies EXACTLY what was reviewed
```

Hands-on: [`examples/01-write-plan-apply`](examples/01-write-plan-apply/) | Your labs: [Lab 01](../labs/lab-01-ec2-user-data/)

---

## 2. Terraform providers

### 2.1 What is a provider?
A **provider** is a plugin (separate binary) that translates Terraform resources into **API calls** for one platform.
Terraform core knows nothing about AWS - the **AWS provider** does.

```mermaid
flowchart LR
    Core["Terraform Core"] -->|gRPC| AWS["provider: hashicorp/aws"]
    Core -->|gRPC| K8S["provider: hashicorp/kubernetes"]
    Core -->|gRPC| GH["provider: integrations/github"]
    Core -->|gRPC| GCP["provider: hashicorp/google"]
    AWS --> A1[("AWS API")]
    K8S --> A2[("Kubernetes API")]
    GH --> A3[("GitHub API")]
    GCP --> A4[("Google Cloud API")]
```

Registry tiers: **Official** (HashiCorp), **Partner** (vendor-maintained), **Community**. Search at <https://registry.terraform.io>.
Utility providers you will meet here: `random`, `local`, `tls`, `time`, `null`, `http`, `archive`, `external`, `cloudinit`.

### 2.2 Declaring and configuring
```hcl
terraform {
  required_providers {
    aws = { source = "hashicorp/aws", version = "~> 6.0" }   # which plugin + version
  }
}
provider "aws" { region = "us-east-1" }                      # how to configure it
```
* `.terraform.lock.hcl` pins the exact version + checksums - **commit it** so teammates and CI get identical plugins.
* Multiple configs of one provider = **aliases** (`provider "aws" { alias = "west" ... }` then `provider = aws.west`).
* Examples: [`02-providers-and-versions`](examples/02-providers-and-versions/)

### 2.3 AWS provider deep dive

| Topic | What to know |
|---|---|
| **Resources** | 1,500+ (`aws_instance`, `aws_vpc`, `aws_s3_bucket`, `aws_eks_cluster`, `aws_iam_role`, ...). Naming: `aws_<service>_<thing>`. |
| **Data sources** | Read-only lookups: `aws_ami`, `aws_vpc`, `aws_caller_identity`, `aws_availability_zones`, `aws_iam_policy_document`, `aws_ssm_parameter`. |
| **Authentication** | env vars -> profile / SSO -> `assume_role` -> instance role / OIDC. Never commit keys. |
| **Region** | Set in the provider (or `AWS_REGION`). Provider v6 adds a per-resource `region` argument. |
| **`default_tags`** | Tag everything automatically (cost allocation!). |
| **`ignore_tags`** | Ignore tags set by other tools (e.g. autoscaling). |
| **Retries & rate limits** | `max_retries`, handled automatically. |
| **Testing without AWS** | `skip_credentials_validation`, `skip_requesting_account_id`, `endpoints {}` (LocalStack). |
| **Version note** | v5 -> v6 removed several deprecated arguments; always read the **upgrade guide** before bumping major versions. |

Typical error and fix:

| Error | Cause | Fix |
|---|---|---|
| `No valid credential sources found` | No AWS creds | `aws configure` / `export AWS_PROFILE=...` |
| `UnauthorizedOperation` | IAM user lacks permission | attach the needed policy |
| `InvalidAMIID.NotFound` | AMI IDs are **per region** | use `data "aws_ami"` |
| `BucketAlreadyExists` | S3 names are **global** | add a random suffix |

Hands-on: [`examples/03-aws-provider-deep-dive`](examples/03-aws-provider-deep-dive/)

### 2.4 Other providers in this repo
* **Google Cloud** - your own basic examples: [`10-projects/04-gcp-basics`](../10-projects/04-gcp-basics/)
* **Kubernetes/Helm** - [`10-projects/05-eks-platform`](../10-projects/05-eks-platform/)
* **tls + local** - generating SSH keys ([Lab 01](../labs/lab-01-ec2-user-data/))

## 3. Exercises
1. Run `terraform plan -out=tfplan` then `terraform show -json tfplan | jq '.resource_changes[].change.actions'`.
2. Change a provider constraint in example 02 from `~> 3.6` to `= 3.5.1` and run `init -upgrade`. What happens to the lock file?
3. Add a third bucket in a third region using another alias.
4. Delete `.terraform/` and `terraform init` again. Why does it work without re-resolving versions?

<details><summary>Answers</summary>

2. The lock file updates to 3.5.1 (re-run `init -upgrade`).
4. `.terraform.lock.hcl` still pins exact versions, so init downloads those same versions.
</details>

**Next:** [Module 04 - CLI & commands](../04-cli-and-commands/README.md)
