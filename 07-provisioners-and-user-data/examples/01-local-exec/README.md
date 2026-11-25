# 01 - `local-exec` provisioner (runs on YOUR machine)
```bash
terraform init && terraform apply -auto-approve && cat provisioner.log
terraform apply -var who=Terraform -auto-approve     # triggers_replace -> provisioners run again
terraform destroy -auto-approve && cat provisioner.log   # "Goodbye!" appended
```
Windows users: change `/bin/bash` to `["PowerShell","-Command"]`.
