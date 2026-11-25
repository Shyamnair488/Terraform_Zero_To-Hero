# 03 - `file` + `remote-exec` on EC2
```bash
terraform init && terraform apply
curl $(terraform output -raw website_url)
terraform destroy
```
If it hangs on "Still creating... waiting for SSH": check the security group allows YOUR current IP, and that the instance has a public IP.
**Why provisioners are a last resort:** they run only at creation, are not part of the plan, can't be rolled back, and failures leave resources *tainted*.
Prefer `user_data` / images (Packer) / Ansible - see the [module README](../../README.md#3-when-to-use-and-when-not-to-use-provisioners).
