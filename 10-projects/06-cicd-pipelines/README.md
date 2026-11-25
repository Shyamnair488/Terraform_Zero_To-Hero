# Project 06 - CI/CD with Terraform (GitHub Actions, Jenkins, GitLab CI)

> Stop running `terraform apply` from laptops. Put infrastructure changes through the same review -> test -> deploy path as application code.

**Time:** 3-4 hours | **Cost:** ~ $0 (Jenkins server ~ $0.02/h if you build it)

## 1. Why CI/CD for Terraform?
| Laptop `apply` | Pipeline `apply` |
|---|---|
| "Works on my machine", different Terraform versions | Same pinned version, same environment every run |
| Credentials on every laptop | **One** short-lived identity (OIDC / instance profile) |
| No review | Plan visible in the pull request, approvals required |
| Invisible history | Every change = commit + pipeline log |
| Easy to apply the wrong thing | Branch rules + environments gate production |

## 2. The standard pipeline
```mermaid
flowchart LR
    PR["Pull request"] --> F["fmt -check"] --> V["validate"] --> L["lint / security scan<br/>tflint, trivy, checkov"] --> P["plan<br/>(posted to PR)"]
    P --> R{"Review +<br/>approval"}
    R -->|"merge to main"| A["apply the SAVED plan"]
    A --> O["outputs / notifications"]
```
Key rules
1. **Remote state with locking** (S3 + `use_lockfile`) - never local state in CI.
2. **`plan -out=tfplan` then `apply tfplan`** - apply exactly what was reviewed.
3. **No long-lived keys**: OIDC (GitHub/GitLab) or instance roles (Jenkins on EC2).
4. **Pin versions**: Terraform version in the pipeline, providers via `.terraform.lock.hcl` (commit it!).
5. **Manual approval** before production; separate state/credentials per environment.
6. **Least privilege** for the pipeline role.
7. Set `TF_IN_AUTOMATION=true` and `-input=false` so Terraform never waits for a prompt.

## 3. Tool comparison
| | GitHub Actions | Jenkins | GitLab CI |
|---|---|---|---|
| Hosting | SaaS (or self-hosted runners) | **you** run the server | SaaS or self-managed |
| Config | `.github/workflows/*.yml` | `Jenkinsfile` (Groovy) | `.gitlab-ci.yml` |
| Keyless AWS auth | OIDC (built in) | instance profile / plugins | OIDC `id_tokens` |
| Approval gate | Environments -> required reviewers | `input` step | `when: manual` |
| Best for | GitHub-hosted repos, quick start | legacy / on-prem / heavy customisation | GitLab-hosted repos |
| In this repo | [`github-actions/`](github-actions/) | [`jenkins/`](jenkins/) | [`gitlab-ci/`](gitlab-ci/) |

Other options: **HCP Terraform** (managed runs + policies + drift detection), **Atlantis** (PR-comment driven `atlantis plan/apply`), **Spacelift/env0/Scalr**.

## 4. What's here
| Folder | Contents |
|---|---|
| [`infra/`](infra/) | the Terraform every pipeline deploys: hardened S3 bucket, S3 backend (partial config) |
| [`github-actions/`](github-actions/) | `terraform.yml` (PR plan comment + gated apply), `terraform-destroy.yml`, `oidc-setup/` (Terraform for the AWS OIDC role) |
| [`jenkins/`](jenkins/) | `Jenkinsfile` + Terraform to build a Jenkins server |
| [`gitlab-ci/`](gitlab-ci/) | `.gitlab-ci.yml` |

## 5. Practice path
1. Create the S3 state bucket ([module 06](../../06-state-and-backends/examples/02-bootstrap-remote-backend/)).
2. Make a **new GitHub repo**, copy `infra/` into it, add the workflow, set secrets/variables (see [`github-actions/README`](github-actions/README.md)).
3. Open a PR that changes the bucket tags -> read the plan comment -> merge -> approve -> verify in AWS.
4. Repeat with Jenkins, then GitLab, to see how the same ideas map across tools.
5. Break it on purpose: introduce a formatting error (`fmt` fails), then a syntax error (`validate` fails), then run two applies at once (lock error).

## 6. Exercises
1. Why is `terraform apply tfplan` safer than running `terraform apply` again after approval?
2. What does the OIDC `sub` condition protect against?
3. How would you add `checkov` to the GitHub workflow and make it block the merge?

<details><summary>Answers</summary>

1. Between plan and apply the world (or code) could change; a saved plan applies exactly the reviewed changes (and fails if state moved).
2. It restricts which repository/branch can assume the role, so other GitHub repos can't use your AWS role.
3. Add a step `pip install checkov && checkov -d <dir>` (non-zero exit blocks) and mark the check "required" in branch protection.
</details>
