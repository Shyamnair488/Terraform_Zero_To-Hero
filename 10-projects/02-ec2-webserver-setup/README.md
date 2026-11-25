# Project 02 - Apache web server on EC2 (generated key pair)

**Your original project.** Terraform generates an SSH key, saves it to `aws/server.pem`, opens ports 22/80/443, and boots Apache with **user data**.

```mermaid
flowchart LR
    TLS[tls_private_key] --> KP[aws_key_pair] --> EC2
    TLS --> PEM["local_file aws/server.pem"]
    SG[security group 22/80/443] --> EC2[aws_instance + user_data] --> OUT["outputs: IP, DNS"]
```

## Run
```bash
chmod +x deploy.sh && ./deploy.sh          # init + apply + prints IP + opens the browser
# or manually
terraform init && terraform apply
curl http://$(terraform output -raw instance_public_ip)
ssh -i aws/server.pem ec2-user@$(terraform output -raw instance_public_ip)
terraform destroy
```
## Notes on your original docs (corrected here)
* The key file is **`aws/server.pem`** (the old README said `mywebserver.pem`).
* The instance type is **`t3.micro`** (old README said `t3.medium`).
* The AMI is now looked up with `data "aws_ami"` instead of a hard-coded ID.
* `usermod -aG apache $USER` ran as root (so `$USER` was root) - it now targets `ec2-user`.
* The security group allows SSH from anywhere - fine for a 10-minute lab, replace with your IP otherwise.

**Concepts practised:** `tls_private_key`, `local_file`, data sources, security group, user data, `depends_on`, outputs.
