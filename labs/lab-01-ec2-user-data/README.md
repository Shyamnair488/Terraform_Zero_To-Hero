# Lab 01 - Variables + Outputs + User Data (bootstrap script)

> *Your note:* "variable + output + User Data (Bootstrapscript)"

**Concepts:** [variables](../../05-variables-and-expressions/README.md), [outputs](../../05-variables-and-expressions/README.md#3-output-variables),
[user data](../../07-provisioners-and-user-data/README.md#5-user-data-with-aws-ec2), `tls_private_key`, `data "aws_ami"`.

```mermaid
flowchart LR
    TLS[tls_private_key] --> KP[aws_key_pair]
    TLS --> PEM[local_file .pem]
    SG[security group + rules] --> EC2
    KP --> EC2[aws_instance]
    UD[bootstrapscript.sh via file()] --> EC2
    EC2 --> OUT["output: http://public-ip"]
```

## Run
```bash
terraform init
terraform plan
terraform apply            # or ./deploy.sh  /  .\deploy.ps1
terraform output instance_public_ip      # wait 3-5 min, then open it
terraform destroy
```
**Cost:** one `t3.small` ~ $0.02/h.

## What changed from your original
| Original | Now | Why |
|---|---|---|
| hard-coded `ami-0add9dc62cfab3c11` | `data "aws_ami"` lookup (variable can still override) | AMI IDs are per-region and go stale |
| fixed names `MyKeyPair`, `MySecurityGroup` | `*_prefix` | no clash when you run several labs |
| bootstrap without swap | 1 GB swap + log file | Vite build can be OOM-killed on small instances |
| `ssh 0.0.0.0/0` hard-coded | `var.ssh_cidr` | easy to restrict |

## Troubleshooting
`ssh -i MyKeyPair.pem ec2-user@<ip>` then `sudo tail -f /var/log/user-data.log`.
