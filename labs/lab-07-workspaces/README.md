# Lab 07 - Workspaces (+ Git branches)

> *Your note:* "workspace create, select + GitHub branch create, switch, apply"

```bash
terraform init
terraform workspace show                    # default
terraform workspace new dev                 # create + switch
terraform apply                             # instance "MyInstance-dev"
terraform workspace new prod
terraform apply                             # a SECOND, independent instance "MyInstance-prod" (12 GB disk)
terraform workspace list
terraform workspace select dev && terraform destroy
terraform workspace select prod && terraform destroy
terraform workspace select default && terraform workspace delete dev && terraform workspace delete prod
```

### Git branch flow
```bash
git switch -c feature/new-instance-type     # branch for the change
terraform workspace select dev              # test in dev first
terraform plan && terraform apply
git add . && git commit -m "bigger dev instance" && git push   # PR + review
git switch main && git merge feature/new-instance-type
terraform workspace select prod && terraform apply             # promote
```
Why do the key pair and security group still work in several workspaces? They use `name_prefix`, so each workspace gets unique names.
Your original used fixed names and `var.env = "Default"`; that would collide in a shared AWS account.

Theory: [Module 08](../../08-workspaces-and-environments/README.md).
