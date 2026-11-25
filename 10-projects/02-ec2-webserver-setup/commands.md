# Commands used in this project

```bash
cd 10-projects/02-ec2-webserver-setup
code .                       # open in VS Code (optional)

terraform init -upgrade
terraform validate
terraform fmt
terraform plan
terraform apply

# check the public IP of the instance in the browser
terraform output instance_public_ip      # then open http://<that-ip>

terraform destroy
```
