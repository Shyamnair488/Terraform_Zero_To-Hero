# Module 06 - State management & backends

> **Goal:** understand what state is and why it is the most important (and most dangerous) file in Terraform,
> then store it safely in **S3 with locking**.

**Time:** 3-4 hours | **Cost:** ~ $0 (S3 + DynamoDB pay-per-request pennies)

## Contents
[1. Role of state](#1-the-role-of-state) | [2. State anatomy](#2-anatomy-of-a-state-file) | [3. Secure state best practices](#3-secure-state-management-best-practices) |
[4. Remote backends](#4-remote-state-backends) | [5. S3 backend](#5-aws-s3-for-remote-storage) | [6. Locking: DynamoDB & native](#6-state-locking) |
[7. Sharing state](#7-sharing-data-between-configurations) | [8. Hands-on](#8-hands-on) | [9. Exercises](#9-exercises)

## 1. The role of state

State (`terraform.tfstate`) is Terraform's **memory**. It stores a mapping:

```
resource "aws_instance" "web"   <------>   i-0abc123def456   (+ every attribute last seen)
```

Without it Terraform could not know *which* real resources belong to your code, so it could not update or destroy them.

```mermaid
flowchart LR
    CODE["Configuration<br/>(desired state)"] --> PLAN{"terraform plan<br/>3-way diff"}
    STATE[("State<br/>(last known)")] --> PLAN
    REAL[("Real cloud<br/>(refreshed)")] --> PLAN
    PLAN --> CHANGES["+ create / ~ update / - destroy"]
```

State is used for: **mapping** code to IDs, **metadata** (dependencies), **performance** (cache of attributes), and **collaboration** (shared truth).

## 2. Anatomy of a state file
```json
{
  "version": 4,
  "terraform_version": "1.17.0",
  "serial": 12,                  // increments on every change
  "lineage": "a1b2-...",         // identity of this state; protects against mixing states
  "outputs": { "ip": { "value": "3.4.5.6", "type": "string" } },
  "resources": [
    { "mode": "managed", "type": "aws_instance", "name": "web",
      "provider": "provider[\"registry.terraform.io/hashicorp/aws\"]",
      "instances": [ { "attributes": { "id": "i-0abc...", "public_ip": "3.4.5.6", "...": "..." } } ] }
  ]
}
```
Also created locally: `terraform.tfstate.backup` (the previous state), `.terraform/` (plugins and backend config), `.terraform.lock.hcl` (provider pins).

Hands-on: [`examples/01-explore-local-state`](examples/01-explore-local-state/) - your own `Day1Test` folder had a state and backup file too.

## 3. Secure state management best practices

| Risk | Why | Do this |
|---|---|---|
| **Secrets in state** | passwords, keys, tokens are stored **in plain text** (even if `sensitive`) | Encrypt state, restrict access, use ephemeral/write-only values, fetch secrets at runtime |
| **State in Git** | leaks secrets, causes merge conflicts | `.gitignore` `*.tfstate*`; **never commit state** |
| **Concurrent runs** | two applies corrupt state | Backend with **locking** |
| **Deleted/corrupted state** | Terraform forgets everything | S3 **versioning** + backups |
| **Too many people with access** | anyone reading state reads secrets | IAM least privilege on the bucket |
| **One giant state** | slow, risky, big blast radius | Split by environment and component (network / data / app) |

Checklist:
- [x] Remote backend (S3 / HCP Terraform / GCS / Azure Blob)
- [x] Encryption at rest (SSE-S3 or **KMS**) and in transit (TLS-only bucket policy)
- [x] Versioning enabled
- [x] Block all public access
- [x] Locking (`use_lockfile = true`, or DynamoDB)
- [x] Separate state per environment (`key = "prod/network/terraform.tfstate"`)
- [x] IAM: only the CI role and a few admins can write
- [x] MFA delete / cross-region replication for critical states (optional)

Minimal IAM policy for the backend user/role:
```json
{ "Version": "2012-10-17", "Statement": [
  { "Effect": "Allow", "Action": ["s3:ListBucket"], "Resource": "arn:aws:s3:::MY-BUCKET" },
  { "Effect": "Allow", "Action": ["s3:GetObject","s3:PutObject","s3:DeleteObject"], "Resource": "arn:aws:s3:::MY-BUCKET/*" }
]}
```
(`DeleteObject` is needed for the native `.tflock` file. For legacy locking also allow `dynamodb:GetItem/PutItem/DeleteItem/DescribeTable` on the table.)

**Keeping secrets out of state (modern):** *ephemeral resources/variables* and *write-only attributes* (Terraform 1.10/1.11+) are never persisted.
Provider support varies (for example `password_wo` style arguments) - check the resource docs.

## 4. Remote state backends

| Backend | Locking | Notes |
|---|---|---|
| `local` (default) | file lock | single user only |
| **`s3`** | **native `use_lockfile` or DynamoDB** | most popular on AWS |
| `gcs` | built-in | Google Cloud Storage |
| `azurerm` | built-in | Azure Blob |
| **HCP Terraform** (`cloud {}` block) | built-in | managed runs, policies, UI |
| `http`, `pg`, `consul`, `kubernetes` | varies | special cases |

## 5. AWS S3 for remote storage
```hcl
terraform {
  backend "s3" {
    bucket       = "my-org-terraform-state"
    key          = "prod/network/terraform.tfstate"   # path inside the bucket
    region       = "us-east-1"
    encrypt      = true
    use_lockfile = true                               # S3-native lock (Terraform >= 1.10)
  }
}
```
The backend block **cannot use variables or references**. Use *partial configuration*:
`backend "s3" {}` + `terraform init -backend-config=backend.hcl` (see [example 03](examples/03-use-remote-backend/)).

Your own Project 6 used exactly this pattern with an explicit bucket and a DynamoDB table - preserved in [`labs/lab-06b-use-remote-backend`](../labs/lab-06b-use-remote-backend/).

## 6. State locking

![state locking](../docs/assets/state-locking.gif)

```mermaid
sequenceDiagram
    participant A as Alice
    participant B as Bob
    participant L as Lock (S3 .tflock / DynamoDB)
    participant S as State in S3
    A->>L: acquire lock
    L-->>A: OK
    B->>L: acquire lock
    L-->>B: DENIED (held by Alice)
    A->>S: write new state
    A->>L: release lock
    B->>L: acquire lock (retry)
    L-->>B: OK
```

### 6.1 DynamoDB locking (your original approach - legacy)
```hcl
resource "aws_dynamodb_table" "lock" {
  name         = "terraform-state-lock"
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "LockID"          # EXACT name required
  attribute { name = "LockID"  type = "S" }
}
# backend: dynamodb_table = "terraform-state-lock"
```
### 6.2 S3 native locking (recommended since Terraform 1.10/1.11)
`use_lockfile = true` writes `<key>.tflock` next to the state using S3 conditional writes. **No extra table to create or pay for.**
DynamoDB locking is **deprecated** and will be removed in a future minor release. To migrate: set both for one release, then drop `dynamodb_table`
and run `terraform init -reconfigure`.

## 7. Sharing data between configurations
`data "terraform_remote_state"` reads another configuration's **outputs** - see [example 04](examples/04-remote-state-data-source/).
Trade-off: the consumer needs read access to the whole state (which may contain secrets). Prefer SSM parameters or data sources when possible.

## 8. Hands-on
| # | What | Cost |
|---|---|---|
| 01 | Explore local state | $0 |
| 02 | Bootstrap S3 (+DynamoDB) backend | ~$0 |
| 03 | Use the remote backend + disaster-recovery test | ~$0 |
| 04 | `terraform_remote_state` | $0 |
| Labs | [06a bootstrap](../labs/lab-06a-remote-backend-bootstrap/) -> [06b use backend](../labs/lab-06b-use-remote-backend/) (your Project 6) | ~$0.02/h EC2 |

## 9. Exercises
1. Where is the sensitive password stored in `terraform.tfstate`? Is it encrypted?
2. Two engineers run `apply` at once with no locking. What can go wrong?
3. Why can't a backend block use `var.bucket`?
4. How would you split state for `dev` and `prod` using one bucket?

<details><summary>Answers</summary>

1. In plain text JSON under the resource's attributes. Only the *bucket* encryption protects it.
2. Lost updates / corrupted state / duplicate or orphaned resources.
3. Backends are initialised before variables are evaluated (use `-backend-config`).
4. Different `key` per environment (`dev/terraform.tfstate`, `prod/...`) or workspaces (Module 08) - ideally separate accounts too.
</details>

**Next:** [Module 07 - Provisioners & user data](../07-provisioners-and-user-data/README.md)
