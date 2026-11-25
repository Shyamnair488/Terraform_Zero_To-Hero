# 01 - Input variables: types, validation, sensitive, and the 5 ways to set them
```bash
terraform init
terraform apply                                   # defaults
terraform apply -var 'replicas=5' -var 'debug=true'   # 1. -var flag (highest priority)
terraform apply -var-file=dev.tfvars.example              # 2. -var-file
terraform apply -var-file=prod.tfvars.example
TF_VAR_app_name=from-env terraform apply          # 3. TF_VAR_<name> environment variable
terraform apply -var 'env=qa'                     # -> validation error
terraform output -raw password                    # sensitive outputs are shown only on request
```
`terraform.tfvars` and `*.auto.tfvars` are loaded automatically.

**Precedence (low -> high):** `default` < env `TF_VAR_*` < `terraform.tfvars` < `*.auto.tfvars` < `-var-file` / `-var` (later wins).
(This repo's `.gitignore` ignores real `*.tfvars` files because they often hold secrets, so the samples here are named `*.tfvars.example`.
In your own projects name them `dev.tfvars` and keep secrets out of git.)
