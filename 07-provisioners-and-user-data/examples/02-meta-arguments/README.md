# 02 - Meta-arguments
```bash
terraform init && terraform apply -auto-approve
terraform apply -var env=staging -auto-approve   # watch `dependent` get replaced (replace_triggered_by)
```
Experiments:
1. Set `prevent_destroy = true`, run `terraform destroy`. Read the error. (Then set it back.)
2. Remove `ignore_changes` and compare the plan after changing `input`.
3. Add `depends_on = [terraform_data.app]` to `workers` and run `terraform graph`.
