# Lab 06a - Create the remote backend (S3 + DynamoDB)

> Your `remote-infra` folder. **Run this BEFORE lab 06b.**

```bash
terraform init && terraform apply
```
This project keeps its **own state locally** - it cannot store state in a bucket it hasn't created yet (chicken-and-egg).
Do **not** destroy it until every project using the bucket is destroyed.

Better-practice version (account-id based name, TLS-only policy, outputs a ready backend snippet):
[`06-state-and-backends/examples/02-bootstrap-remote-backend`](../../06-state-and-backends/examples/02-bootstrap-remote-backend/).
