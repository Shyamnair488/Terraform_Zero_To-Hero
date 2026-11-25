# Glossary

| Term | Meaning |
|---|---|
| **IaC** | Infrastructure as Code - managing infrastructure through versioned files |
| **HCL** | HashiCorp Configuration Language, Terraform's syntax |
| **Provider** | Plugin that talks to one platform's API (aws, google, kubernetes ...) |
| **Resource** | An infrastructure object Terraform creates/manages |
| **Data source** | Read-only lookup of something that already exists |
| **State** | Terraform's record of what it manages (`terraform.tfstate`) |
| **Backend** | Where state is stored and how operations run (local, S3, HCP Terraform) |
| **Lock** | Mechanism preventing two runs from changing the same state concurrently |
| **Plan** | Preview of changes (desired vs. state vs. real) |
| **Apply** | Executing the plan |
| **Drift** | Real infrastructure changed outside Terraform |
| **Module** | Reusable folder of Terraform code; the root folder is the *root module* |
| **Registry** | registry.terraform.io - public providers and modules |
| **Workspace** | Named separate state for the same configuration |
| **Meta-argument** | Argument usable on any resource: `count`, `for_each`, `depends_on`, `provider`, `lifecycle` |
| **Provisioner** | Script/file step run during resource create/destroy (last resort) |
| **Tainted** | Marked for replacement on next apply (use `-replace` now) |
| **Interpolation** | Embedding expressions in strings: `"${var.x}"` |
| **Splat** | `resource[*].attr` - attribute from every instance |
| **Dynamic block** | Generates repeated nested blocks |
| **Lock file** | `.terraform.lock.hcl` pinning provider versions/checksums |
| **Ephemeral value** | Value never stored in state/plan (1.10+) |
| **Write-only attribute** | Resource argument sent to the provider but not stored in state (1.11+) |
| **OpenTofu** | Open-source (MPL) fork of Terraform under the Linux Foundation, CLI `tofu` |
| **HCP Terraform** | HashiCorp's managed platform (remote runs, state, policy, Stacks) |
| **Sentinel / OPA** | Policy-as-code engines for guardrails |
| **Terragrunt** | Wrapper that keeps multi-environment Terraform DRY |
| **Atlantis** | Self-hosted pull-request automation for Terraform |
| **OIDC** | OpenID Connect - lets CI jobs get temporary cloud credentials without stored keys |
| **EKS** | Amazon Elastic Kubernetes Service |
| **Node group** | Set of worker EC2 instances for a cluster |
| **IRSA / Pod Identity** | Ways to give pods AWS permissions |
| **Access entry** | EKS API-managed mapping of IAM principals to Kubernetes permissions (replaces `aws-auth`) |

## Other tools compared (one-liners)
* **Pulumi** - IaC in real programming languages (TypeScript, Python, Go ...).
* **AWS CDK** - define AWS infra in code that synthesises CloudFormation.
* **Crossplane** - manage cloud infrastructure through Kubernetes CRDs.
* **Packer** - build machine images; pairs with Terraform.
* **Ansible / Chef / Puppet** - configuration management (software inside servers).
