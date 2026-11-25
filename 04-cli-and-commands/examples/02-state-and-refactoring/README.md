# 02 - State commands & safe refactoring
```bash
terraform init && terraform apply -auto-approve

# 1. Inspect state
terraform state list
terraform state show local_file.old_name

# 2. Rename WITHOUT destroying (CLI way)
terraform state mv local_file.old_name local_file.new_name
#    -> now rename the block in main.tf to "new_name", then:
terraform plan                       # "No changes"  (if you forgot the mv you would see destroy+create!)

# 3. Rename WITHOUT destroying (modern, reviewable way): a `moved` block
#    rename new_name -> final_name in main.tf, uncomment/add a `moved {}` block, then terraform plan

# 4. Make Terraform FORGET a resource (file stays on disk)
terraform state rm local_file.extra
terraform plan                       # wants to create extra.txt again because it's in code but not in state

# 5. Force re-creation of one resource (replaces the old `taint`)
terraform apply -replace=local_file.final_name

# 6. Look at / back up raw state
terraform state pull > backup.tfstate

# 7. Target a single resource (emergency use only!)
terraform plan -target=local_file.extra
```
