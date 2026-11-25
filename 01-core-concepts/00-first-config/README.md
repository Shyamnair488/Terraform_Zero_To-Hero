# 00 - Your first configuration (no cloud account needed)

```bash
cd 01-core-concepts/00-first-config
terraform init        # downloads the random + local providers
terraform plan        # shows "Plan: 2 to add"
terraform apply       # type yes
cat hello.txt         # your file!
terraform output      # see outputs
terraform destroy     # removes hello.txt again
```

![terminal demo](../../docs/assets/terminal-demo.gif)

## Try these experiments
1. Run `terraform apply` a second time - what does *"No changes"* tell you?
2. Edit `length = 3` and run `terraform plan`. Which resource changes? Which one is *replaced*, and why? (`-/+` = destroy and re-create)
3. Delete `hello.txt` by hand and run `terraform plan`. Terraform notices the **drift** and wants to recreate it.
4. Open `terraform.tfstate` and find `random_pet`. This file is Terraform's memory.
5. Run `terraform apply -replace=random_pet.name` to force a new name.

## Compare with your original "Day 1" file
Your first test created an S3 bucket + EC2 instance in one file. The AWS version is in
[`../../labs/lab-00-day1-s3-ec2`](../../labs/lab-00-day1-s3-ec2/) with two fixes you should know about:
* `acl = "private"` on `aws_s3_bucket` is **deprecated** (buckets are private by default now).
* A hard-coded AMI ID (`ami-0c55b...`) is old and region-specific. Look AMIs up with a `data` source instead.
