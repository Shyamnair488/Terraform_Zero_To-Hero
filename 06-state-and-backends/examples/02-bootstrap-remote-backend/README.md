# 02 - Bootstrap the remote backend (S3 + DynamoDB)
```bash
terraform init && terraform apply
terraform output -raw backend_snippet      # copy this into ../03-use-remote-backend/backend.hcl
```
Run this **first**, once per AWS account/region. It stores its own state locally (it can't use the bucket it is creating).
Your original `remote-infra` folder is now [`labs/lab-06a-remote-backend-bootstrap`](../../../labs/lab-06a-remote-backend-bootstrap/).
