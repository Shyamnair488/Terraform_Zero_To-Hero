# 03 - Use the remote backend
```bash
cp backend.hcl.example backend.hcl        # edit the bucket name
terraform init -backend-config=backend.hcl
terraform apply
aws s3 ls s3://<bucket>/demo/            # your state lives here
ls                                        # no local terraform.tfstate!
```
### Recover-from-disaster test (from your Project 6 notes)
```bash
rm -rf .terraform terraform.tfstate*      # simulate a new laptop / lost files
terraform init -backend-config=backend.hcl
terraform plan                            # "No changes" - Terraform pulled everything back from S3
```
### Watch locking work
Run `terraform apply` in two terminals at once; the second one fails with *Error acquiring the state lock*.

![locking](../../../docs/assets/state-locking.gif)

### Migrating local -> remote
Add the `backend "s3" {}` block, then `terraform init -backend-config=backend.hcl -migrate-state`.
