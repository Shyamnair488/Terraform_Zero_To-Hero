<div align="center">

# Terraform: Zero to Hero

**A complete, hands-on, learn-by-doing Terraform course - from "what is IaC?" to EKS, CI/CD and Ansible.**

![Terraform](https://img.shields.io/badge/Terraform-1.9%2B-7B42BC?logo=terraform&logoColor=white)
![AWS provider](https://img.shields.io/badge/AWS%20provider-6.x-FF9900?logo=amazonaws&logoColor=white)
![Level](https://img.shields.io/badge/level-beginner%20%E2%86%92%20advanced-2ea44f)
![License](https://img.shields.io/badge/license-MIT-blue)

![Terraform workflow](docs/assets/workflow.gif)

</div>

---

## What is this?

One repository that teaches **all of Terraform** in 10 modules. Every module has:

* a **README** with theory, diagrams (Mermaid + animated GIFs), tables and cheat sheets
* **runnable examples** - most run **offline for $0** (`random`/`local` providers), the AWS ones are small and clearly marked with their cost
* **exercises with answers** to check yourself
* your own code from the *TWS* course, cleaned up and explained, as hands-on **labs** and **projects**

> New to Terraform? Start at [Module 01](01-core-concepts/README.md) and follow the numbers.
> Short on time? Follow the [8-week plan](docs/learning-path.md) or jump to the [cheat sheet](docs/cheatsheet.md).

![terminal demo](docs/assets/terminal-demo.gif)

## Learning roadmap

```mermaid
flowchart LR
    M1["01 Core concepts<br/>IaC, history, setup"] --> M2["02 HCL in depth<br/>blocks, loops, functions"]
    M2 --> M3["03 Workflow and providers<br/>init/plan/apply, AWS"]
    M3 --> M4["04 CLI and commands<br/>import, state, debug"]
    M4 --> M5["05 Variables<br/>inputs, outputs, locals"]
    M5 --> M6["06 State and backends<br/>S3, locking"]
    M6 --> M7["07 Provisioners<br/>user data, meta-args"]
    M7 --> M8["08 Workspaces<br/>dev / staging / prod"]
    M8 --> M9["09 Modules<br/>registry + custom"]
    M9 --> M10["10 Projects<br/>EKS, CI/CD, Ansible"]
    L["labs/ 00-08<br/>your own projects"] -.-> M5 & M6 & M8 & M9
```

## Table of contents (topic -> where it is covered)

| # | Module | Topics covered | Examples | Cost |
|---|---|---|---|---|
| **01** | [Core Concepts](01-core-concepts/README.md) | Definition & history, current trends & news, IaC and why it matters, Terraform vs Ansible, Terraform vs CloudFormation, setup on local machine and **AWS EC2** | first config, EC2 workstation | $0 |
| **02** | [HCL in Depth](02-hcl-in-depth/README.md) | Blocks / arguments / attributes, `provider` `resource` `variable` `output` `module`, expressions & functions, string interpolation, `count`, `for_each`, conditionals, `for` expressions | 6 offline examples | $0 |
| **03** | [Workflow & Providers](03-workflow-and-providers/README.md) | Write-Plan-Apply, `init` `plan` `apply`, what providers are, **AWS provider deep dive** | 3 examples | ~$0 |
| **04** | [CLI & Commands](04-cli-and-commands/README.md) | `init plan apply destroy refresh validate fmt`, `taint` (`-replace`), `import`, `graph`, state manipulation, **debugging** | 4 labs | ~$0 |
| **05** | [Variables & Expressions](05-variables-and-expressions/README.md) | Input / output / local variables, conditional expressions, **dynamic blocks** | 3 examples | ~$0 |
| **06** | [State & Backends](06-state-and-backends/README.md) | Role of state, **secure state practices**, remote backends, **S3**, **DynamoDB locking** (+ native S3 locking) | 4 examples | ~$0 |
| **07** | [Provisioners & User Data](07-provisioners-and-user-data/README.md) | `file`, `local-exec`, `remote-exec`, use cases, **meta-arguments**, EC2 **user data** | 4 examples | ~$0.01/h |
| **08** | [Workspaces](08-workspaces-and-environments/README.md) | What workspaces are, dev/staging/prod, create & switch | 2 examples | $0 |
| **09** | [Modules](09-modules/README.md) | What modules are, registry modules, custom modules, structure, best practices, outputs | 3 examples + reusable module | ~$0 |
| **10** | [Projects](10-projects/README.md) | **EKS** (why, networking, IAM/SG, cluster & node groups, modules, `kubectl`, health), **CI/CD** (Jenkins, GitHub Actions, GitLab CI), **Terraform + Ansible multi-env** | 7 projects | up to ~$0.25/h |
| - | [Labs](labs/README.md) | Your TWS Projects 1-8 + Day-1 + remote-infra, step by step | 10 labs | ~$0.02-0.06/h |
| - | [Docs](docs/README.md) | Learning path, cheat sheet, glossary, 40 interview Qs, troubleshooting, cost guide | | |

### Your handwritten notes - where they went
| Note | Covered in |
|---|---|
| "AWS" (setup) | [01 - AWS account & credentials](01-core-concepts/README.md#52-aws-account-and-credentials-the-handwritten-aws-note) |
| "meta args" (provisioners) | [07 - Meta-arguments](07-provisioners-and-user-data/README.md#4-meta-arguments-your-handwritten-note) |
| "source =" (EKS health/modules) | [EKS - Using modules](10-projects/05-eks-platform/README.md#5-using-terraform-modules-for-deployment) |
| "delete state file, init gets it back" | [Lab 06b](labs/lab-06b-use-remote-backend/README.md) |
| "workspace create/select + GitHub branch" | [Lab 07](labs/lab-07-workspaces/README.md), [Module 08](08-workspaces-and-environments/README.md) |

## Repository layout

```
terraform-zero-to-hero/
├── README.md                      <- you are here
├── 01-core-concepts/              theory + first config + EC2 workstation
├── 02-hcl-in-depth/               syntax, loops, conditionals (offline examples)
├── 03-workflow-and-providers/     init/plan/apply, AWS provider
├── 04-cli-and-commands/           commands, state surgery, import, debugging
├── 05-variables-and-expressions/  variables, outputs, locals, dynamic blocks
├── 06-state-and-backends/         state, S3 backend, locking, remote state
├── 07-provisioners-and-user-data/ provisioners, meta-arguments, user data
├── 08-workspaces-and-environments/
├── 09-modules/                    registry + custom modules (modules/ec2-web)
├── 10-projects/
│   ├── 01-ec2-variables-output/   (your project)
│   ├── 02-ec2-webserver-setup/    (your project)
│   ├── 03-static-site-on-ec2/     (your Villa Haven project)
│   ├── 04-gcp-basics/             (your GCP project)
│   ├── 05-eks-platform/           from-scratch + modules + k8s app + verify script
│   ├── 06-cicd-pipelines/         GitHub Actions, Jenkins, GitLab CI
│   └── 07-terraform-ansible/      multi-environment provisioning + configuration
├── labs/                          your TWS Projects 1-8, step by step
├── docs/                          cheat sheet, glossary, interview Qs, learning path, assets/
├── scripts/                       installers, validate-all, cleanup-check, make_gifs.py
├── .github/workflows/validate.yml CI for this repo (fmt + validate everything)
├── Makefile  .gitignore  .editorconfig  .pre-commit-config.yaml  .tflint.hcl  LICENSE
```

## Quick start (5 minutes, no cloud account)

```bash
git clone https://github.com/<you>/terraform-zero-to-hero.git
cd terraform-zero-to-hero
./scripts/install-terraform-linux.sh        # or -mac.sh / -windows.ps1  (or install manually)
terraform version

cd 01-core-concepts/00-first-config
terraform init && terraform apply           # creates hello.txt - no AWS needed
terraform destroy
```

## How to use each module
1. Read the module **README** (theory + diagrams).
2. Run its **examples** (`terraform init && terraform plan && terraform apply`).
3. **Break things on purpose** - change values, delete state, remove list items - and read the plan.
4. Do the **exercises** at the end, then the matching [lab](labs/README.md).
5. `terraform destroy` every time.

### Visual aids you'll meet
| Visual | Where |
|---|---|
| Animated workflow (write > init > plan > apply) | above, [Module 03](03-workflow-and-providers/README.md) |
| Live terminal demo | above, [first config](01-core-concepts/00-first-config/README.md) |
| `count` vs `for_each` animation | [Module 02](02-hcl-in-depth/README.md), [Lab 02](labs/lab-02-count/README.md) |
| State locking animation | [Module 06](06-state-and-backends/README.md) |
| Mermaid architecture / sequence / flow diagrams | every module (render natively on GitHub) |

![count vs for_each](docs/assets/count-vs-foreach.gif)
![state locking](docs/assets/state-locking.gif)

## Prerequisites
* A laptop with a terminal (Linux, macOS, or Windows + WSL/PowerShell) and Git
* Basic command-line comfort. No prior cloud or Terraform knowledge needed.
* For AWS modules: an AWS account (use a **sandbox**), the AWS CLI, and a **billing alert**. See [cost guide](docs/cost-and-cleanup.md).
* Optional later: `kubectl` (EKS), Ansible, a GitHub/GitLab account (CI/CD).

## Costs & safety (please read)
Offline examples cost **$0**. AWS examples are small, but **EKS (~$0.20/h), NAT gateways (~$0.045/h) and running EC2 instances bill by the hour**.
Always `terraform destroy` and run `./scripts/cleanup-check.sh`. Details: [docs/cost-and-cleanup.md](docs/cost-and-cleanup.md).

## Validate the whole repo
```bash
make fmt          # terraform fmt -recursive
make validate     # init -backend=false + validate in every folder (no credentials needed)
```
The same checks run in GitHub Actions ([`.github/workflows/validate.yml`](.github/workflows/validate.yml)).

## Versions this repo targets
Terraform **>= 1.9** (labs using S3-native locking need **>= 1.10**; current line at time of writing: 1.17.x), AWS provider **~> 6.0**, EKS module **~> 21.0**, VPC module **~> 6.0**.
Cloud APIs and module inputs change - if something fails after an upgrade, read that provider/module's upgrade guide.
**OpenTofu** users: replace `terraform` with `tofu`; nearly everything works unchanged.

## Contributing
Found a typo or outdated command? Open an issue or PR. Run `make fmt validate` first.

## License
MIT - see [LICENSE](LICENSE). Learning material compiled from your course notes, official HashiCorp/AWS documentation and community best practices.
