# Project 03 - Deploy a React (Vite) site on EC2 with Terraform

**Your Villa Haven project.** The most "production-like" of your EC2 projects: no hard-coded AMI, optional SSH, IMDSv2, encrypted volume,
`templatefile()` user data, and a **`dynamic` block** that adds the SSH rule only when a key pair is supplied.

```
Terraform -> EC2 (AL2023) -> bootstrap.sh -> git clone -> npm build -> Apache /var/www/html -> http://<public-ip>
```

```mermaid
flowchart LR
    DS["data: AMI, default VPC,<br/>subnets, AZs"] --> EC2
    SG["security group<br/>HTTP + dynamic SSH"] --> EC2["aws_instance<br/>user_data = templatefile(bootstrap.sh)"]
    EC2 --> OUT["outputs: website_url, ssh_command ..."]
```

## Run
```bash
cp terraform.tfvars.example terraform.tfvars   # optional: enable SSH
terraform init -upgrade
terraform validate && terraform fmt
terraform plan
terraform apply
terraform output website_url                   # ready ~3-5 minutes after apply
terraform destroy
```
## What you can learn from this code
| Feature in `main.tf` | Concept | Module |
|---|---|---|
| `data "aws_ami"` / `aws_vpc` / `aws_subnets` | data sources | [03](../../03-workflow-and-providers/README.md) |
| `default_tags` | provider config | [03](../../03-workflow-and-providers/README.md) |
| `dynamic "ingress"` + `var.key_name != null` | dynamic blocks, conditionals | [05](../../05-variables-and-expressions/README.md) |
| `templatefile()` + `user_data_replace_on_change` | user data | [07](../../07-provisioners-and-user-data/README.md) |
| `lifecycle { create_before_destroy }` | meta-arguments | [07](../../07-provisioners-and-user-data/README.md) |
| `metadata_options`, encrypted root disk | security hardening | |

## Troubleshooting
| Symptom | Fix |
|---|---|
| Page not loading right after apply | build still running - wait 3-5 min |
| Still not loading | enable SSH (`key_name`), `sudo tail -100 /var/log/user-data.log` |
| `no dist/ or build/ folder` | check the repo's build output directory |
| Blank page / broken assets | Vite `base` must be `/` |
| Changed script but nothing updates | `terraform apply` again - user data changes recreate the instance |

Your full screenshot guide: [`docs/Villa-Haven-Deployment-Guide.pdf`](docs/Villa-Haven-Deployment-Guide.pdf)
