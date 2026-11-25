# 01 - Core commands tour
Run each command and read its output:
```bash
terraform fmt -check          # is formatting correct? (use `terraform fmt` to fix)
terraform init
terraform validate            # syntax + internal consistency (no cloud calls)
terraform plan
terraform apply
terraform output pet
terraform show                # print the current state in human form
terraform refresh             # (deprecated alias) -> prefer: terraform apply -refresh-only
terraform graph               # DOT graph; render: terraform graph | dot -Tpng > graph.png
terraform destroy
```
