# 04 - EC2 user data (+ `templatefile`)
```bash
terraform init && terraform apply
# wait ~1 minute
curl $(terraform output -raw website_url)
terraform destroy
```
Look at the plan output for `user_data` - Terraform shows a hash, not the script. See your real-world versions in
[Lab 01](../../../labs/lab-01-ec2-user-data/) and the [Villa Haven project](../../../10-projects/03-static-site-on-ec2/).
