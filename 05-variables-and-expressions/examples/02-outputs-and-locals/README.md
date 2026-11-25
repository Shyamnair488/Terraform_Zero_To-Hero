# 02 - Outputs and locals
```bash
terraform init && terraform apply -auto-approve
terraform output                    # all outputs
terraform output bucket_name        # one (quoted)
terraform output -raw bucket_name   # one, no quotes - perfect for scripts: ssh ec2-user@$(terraform output -raw ip)
terraform output -json | jq
```
Outputs matter because **modules return values through them** and CI jobs read them.
