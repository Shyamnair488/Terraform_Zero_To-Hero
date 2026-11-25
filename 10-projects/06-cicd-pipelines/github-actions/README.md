# GitHub Actions + Terraform

```mermaid
sequenceDiagram
    participant Dev
    participant GH as GitHub
    participant AWS as AWS (STS)
    Dev->>GH: open Pull Request
    GH->>AWS: OIDC token -> AssumeRoleWithWebIdentity
    AWS-->>GH: temporary credentials (1 hour)
    GH->>GH: fmt, validate, scan, plan
    GH-->>Dev: plan posted as PR comment
    Dev->>GH: merge to main
    GH-->>Dev: waits for approval (environment)
    GH->>GH: terraform apply tfplan
```

## Setup (once)
1. Bootstrap state storage: [`06-state-and-backends/examples/02-bootstrap-remote-backend`](../../../06-state-and-backends/examples/02-bootstrap-remote-backend/).
2. Create the OIDC role: `cd oidc-setup && terraform init && terraform apply -var github_repo=OWNER/REPO -var state_bucket=<bucket>`.
3. In your GitHub repo -> Settings:
   * **Secrets -> `AWS_ROLE_ARN`** = the `role_arn` output
   * **Variables -> `TF_STATE_BUCKET`** = your bucket, **`TF_ENV`** = `dev`
   * **Environments -> `production`** -> add *Required reviewers* (manual approval)
4. Copy `terraform.yml` to `.github/workflows/` (and adjust the `paths:` and `TF_WORKING_DIR` to where the code lives in your repo).
5. Open a PR that changes `infra/` and watch it plan; merge and approve.

Also supports `workflow_dispatch` and a separate **manual destroy** workflow (`terraform-destroy.yml`).
> The S3 role in `oidc-setup` is intentionally small. For other resources scope the policy to exactly what the pipeline manages. Never give a CI role `AdministratorAccess` in a shared account.
