# 05 - Conditional expressions
```bash
terraform init
terraform apply -auto-approve
terraform apply -var env=prod -auto-approve
terraform apply -var enable_banner=false -auto-approve   # banner.txt is destroyed
terraform apply -var env=qa                              # validation error!
```
Also see your own [Lab 03](../../../labs/lab-03-conditional-expression/), which sizes an EBS volume by environment.
