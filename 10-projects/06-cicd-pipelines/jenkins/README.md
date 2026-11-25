# Jenkins + Terraform

```mermaid
flowchart LR
    GIT[(Git repo)] -->|webhook / poll| J["Jenkins pipeline"]
    J --> S1[Init] --> S2["Format and Validate"] --> S3[Plan] --> S4{"Manual approval"} --> S5[Apply]
    J -->|"instance profile or credential"| AWS[(AWS)]
    S1 -.-> STATE[("S3 state + lock")]
```

## 1. Create a Jenkins server with Terraform (optional)
```bash
cd jenkins-server && terraform init && terraform apply
# wait ~3 min, then open the jenkins_url output. Get the unlock password via SSM (see output).
```
## 2. Configure Jenkins
1. Install suggested plugins + **AnsiColor**, **AWS Credentials**, **Pipeline: Stage View**.
2. AWS access: the server already has an **instance profile**. (Alternative: Manage Jenkins -> Credentials -> add *AWS Credentials* with id `aws-terraform`.)
3. New Item -> **Pipeline** -> *Pipeline script from SCM* -> your repo -> Script path: `10-projects/06-cicd-pipelines/jenkins/Jenkinsfile` (or move it to the repo root).
4. Edit `STATE_BUCKET` in the Jenkinsfile, then **Build with Parameters**.

## 3. What the pipeline does
| Stage | Purpose |
|---|---|
| Init | download providers, connect to S3 backend |
| Format & Validate | fail fast on style/syntax problems |
| Plan | save `tfplan` as a build artifact |
| Approval | human gate (`input`, 30 min timeout) |
| Apply | applies **the saved plan** - exactly what was reviewed |
| Destroy | only when ACTION=destroy |

`disableConcurrentBuilds()` + S3 locking prevent two applies at once. Destroy the Jenkins server when finished: `terraform destroy`.
