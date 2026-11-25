# 04 - Sharing data between configurations: `terraform_remote_state`
```bash
(cd producer && terraform init && terraform apply -auto-approve)
(cd consumer && terraform init && terraform apply -auto-approve)   # prints the producer's VPC id
```
Only **outputs** are readable. In real life the producer uses an S3 backend and the consumer points at the same bucket/key.
Alternative that avoids sharing state access: look things up with data sources (`data "aws_vpc"`) or SSM Parameter Store.
