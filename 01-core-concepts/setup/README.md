# Setup guide (Local machine + AWS)

See the main [module README](../README.md#5-setup---local-machine--aws-ec2). Scripts live in [`/scripts`](../../scripts):

| OS | Command |
|----|---------|
| Ubuntu/Debian/Amazon Linux | `./scripts/install-terraform-linux.sh` |
| macOS | `./scripts/install-terraform-mac.sh` |
| Windows | `scripts\install-terraform-windows.ps1` (PowerShell as admin) |

## AWS credentials - pick ONE
```bash
aws configure                 # access key + secret (simple; fine for a sandbox)
aws configure sso             # best for organisations (short-lived creds)
export AWS_PROFILE=myprofile  # choose a named profile
aws sts get-caller-identity   # PROVE it works - always run this first
```
Never hard-code keys in `.tf` files and never commit them.
