# 01 - Explore the state file
```bash
terraform init && terraform apply -auto-approve
cat terraform.tfstate | jq '.resources[] | {type, name}'
grep -n '"result"' terraform.tfstate         # <- the "sensitive" password, in plain text!
terraform state list
terraform state show random_pet.demo
```
Now `rm terraform.tfstate` and run `terraform plan`: Terraform thinks **nothing exists** and wants to create everything again.
That is why losing state is painful - and why **remote, versioned, encrypted state** matters.
