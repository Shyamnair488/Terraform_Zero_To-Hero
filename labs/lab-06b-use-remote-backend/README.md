# Lab 06b - Use the remote backend (S3 + locking)

> *Your note:* "run project 6, then the remote infra, and even delete the state file - we can do `init` and get all data back."

**Order matters:**
```bash
# 1. create the bucket (once)
cd ../lab-06a-remote-backend-bootstrap && terraform init && terraform apply

# 2. use it
cd ../lab-06b-use-remote-backend
cp backend.hcl.example backend.hcl        # edit bucket name if you changed it
terraform init -backend-config=backend.hcl
terraform apply

# 3. THE EXPERIMENT from your notes: destroy your local copy of everything and recover
rm -rf .terraform terraform.tfstate*      # (there is no local state anyway - it is in S3)
terraform init -backend-config=backend.hcl
terraform plan                            # "No changes" -> state came back from S3

# 4. cleanup: destroy THIS lab first, bucket lab last
terraform destroy
```
Why a partial config? A `backend` block cannot use variables, and hard-coding bucket names (your original) makes the lab non-portable.

**Locking:** `backend.hcl.example` enables S3-native locking (`use_lockfile`, Terraform >= 1.10). The classic `dynamodb_table` line is shown too (deprecated).
