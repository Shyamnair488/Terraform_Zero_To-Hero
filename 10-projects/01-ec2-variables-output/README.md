# Project 01 - EC2 with variables and outputs

**Your original project**, the minimal pattern every Terraform project follows: `main.tf` + `variables.tf` + `outputs.tf`.

```mermaid
flowchart LR
    V["variables.tf<br/>micro = t3.micro"] --> M["main.tf<br/>aws_instance.webserver"] --> O["outputs.tf<br/>id, public_ip, ssh command"]
```

```bash
./script.sh                      # init + plan + apply -auto-approve   (your original script)
terraform output instance_connect_command
terraform destroy
```
**Practice:** override the size with `terraform apply -var micro=t3.small`; change `count = 1` to `2` and update the outputs to use `[*]`.
