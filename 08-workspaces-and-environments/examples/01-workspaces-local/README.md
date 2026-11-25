# 01 - Workspaces hands-on (offline)
```bash
terraform init
terraform workspace show                 # default
terraform apply -auto-approve            # creates out/default-report.txt

terraform workspace new dev              # create AND switch
terraform apply -auto-approve            # out/dev-report.txt   (separate state!)
terraform workspace new prod
terraform apply -auto-approve

terraform workspace list                 # * marks the current one
ls terraform.tfstate.d/                  # one folder of state per workspace
terraform workspace select dev
terraform destroy -auto-approve          # only destroys DEV's files

terraform workspace select default
terraform workspace delete dev           # can't delete the current workspace
```
