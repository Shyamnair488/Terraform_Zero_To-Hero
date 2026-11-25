# GitLab CI + Terraform

```mermaid
flowchart LR
    A[push / merge request] --> B["validate<br/>fmt + validate"] --> C["plan<br/>artifact: tfplan"] --> D{"manual<br/>apply button"} --> E[apply]
    E -. optional .-> F["manual destroy"]
```
1. Create a GitLab project and push this repo (or the `infra/` folder).
2. Settings -> CI/CD -> Variables: `AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY` (masked + protected) and `TF_STATE_BUCKET`.
   Better: use OIDC (see the bottom of the file) so no keys are stored.
3. Copy `.gitlab-ci.yml` to the repo root and adjust `TF_ROOT`.
4. Push a branch -> merge request pipeline runs fmt/validate/plan. Merge to the default branch -> press **Play** on `apply`.

*Terraform state option:* GitLab offers a built-in Terraform HTTP state backend (`backend "http"` with `$CI_JOB_TOKEN`) - handy if you don't use S3.
