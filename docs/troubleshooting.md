# Troubleshooting guide

See also [Module 04 - debugging](../04-cli-and-commands/README.md#5-debugging-terraform-issues).

| Symptom | Cause | Fix |
|---|---|---|
| `terraform: command not found` | not installed / PATH | run `scripts/install-terraform-*.sh`, reopen terminal |
| `Error: Failed to query available provider packages` | no internet / proxy / registry blocked | check network, `terraform init` again |
| `No valid credential sources found` | AWS auth missing | `aws configure`, `aws sts get-caller-identity`, `AWS_PROFILE` |
| `ExpiredToken` | SSO/session expired | re-login (`aws sso login`) |
| `InvalidAMIID.NotFound` | AMI from a different region | use `data "aws_ami"` |
| `InvalidKeyPair.Duplicate` / `already exists` | name reused across runs | use `*_prefix` / unique names, or import/delete old one |
| `BucketAlreadyExists` | S3 names are global | add random suffix / account id |
| `VcpuLimitExceeded` | account vCPU quota | smaller/fewer instances or request quota increase |
| `Error acquiring the state lock` | concurrent run or crash | wait; `terraform force-unlock ID` if you're sure |
| `Backend configuration changed` | edited backend block | `terraform init -reconfigure` or `-migrate-state` |
| `Unsupported argument` after upgrade | provider/module major version changed | read upgrade guide; check the docs of YOUR version |
| `Cycle:` | circular reference | split resources / use separate rule resources |
| Plan keeps showing changes | `timestamp()`, unordered sets, provider-normalised values | `ignore_changes`, sort lists, upgrade provider |
| `Invalid for_each argument` (known after apply) | keys depend on unknown values | use static keys or `-target` first apply |
| `terraform destroy` hangs on VPC | leftover ENIs/LBs/EKS-created resources | delete K8s services first; check `scripts/cleanup-check.sh` |
| EC2 website not loading | user data still running / SG closed | wait 3-5 min; `sudo tail /var/log/user-data.log`; check port 80 |
| SSH `Permission denied (publickey)` | wrong key/user | `chmod 400 key.pem`; user `ec2-user` on Amazon Linux |
| `Warning: ... Deprecated` | provider evolved | follow the suggested replacement; don't ignore for long |
| Windows: `.sh` fails with `\r` errors | CRLF line endings | `dos2unix file.sh` (repo `.editorconfig` forces LF) |
