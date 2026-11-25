# 02 - One codebase, one `.tfvars` file per environment
```bash
terraform init
terraform workspace new dev     && terraform apply -var-file=envs/dev.tfvars     -auto-approve
terraform workspace new staging && terraform apply -var-file=envs/staging.tfvars -auto-approve
terraform workspace new prod    && terraform apply -var-file=envs/prod.tfvars    -auto-approve
```
**Workspace = separate state, `.tfvars` = separate values.** Together they are the most common beginner-to-intermediate pattern.
Danger: running `-var-file=envs/prod.tfvars` while in the `dev` workspace! Guard against it with a `validation` or CI that derives both from the same name.
