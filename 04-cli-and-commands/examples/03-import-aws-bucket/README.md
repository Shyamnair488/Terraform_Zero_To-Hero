# 03 - `terraform import` (adopt existing infrastructure)
```bash
# 1. create a bucket the "old" way
export B=tfzh-import-$RANDOM
aws s3api create-bucket --bucket $B --region us-east-1

# 2. adopt it
terraform init
terraform plan  -var bucket_name=$B      # shows: "1 to import"
terraform apply -var bucket_name=$B      # state now owns the bucket

# 3. let Terraform WRITE the config for you (great for big imports)
#    (remove the resource block first, keep the import block)
terraform plan -generate-config-out=generated.tf -var bucket_name=$B

# 4. clean up
terraform destroy -var bucket_name=$B
```
Old CLI form (still works): `terraform import aws_s3_bucket.adopted $B` - but `import` blocks are reviewable in a PR, so prefer them.
