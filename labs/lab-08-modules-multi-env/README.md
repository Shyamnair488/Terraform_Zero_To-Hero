# Lab 08 - Custom module, multi-environment (dev / staging / prod)

> Your Project 8: one `infra-app` module (EC2 + S3 + DynamoDB) called three times.

```mermaid
flowchart TB
    ROOT["root main.tf"] --> D["module dev-infr<br/>1 x t3.micro"]
    ROOT --> S["module staging-infr<br/>1 x t3.small"]
    ROOT --> P["module prod-infr<br/>2 x t3.micro"]
    D & S & P --> MOD["./infra-app<br/>ec2.tf, s3.tf, dynamodb.tf"]
```

```bash
terraform init
terraform plan            # ~50 resources; read it carefully
terraform apply
terraform output
terraform destroy
```
**Cost:** 4 EC2 instances while it runs (~$0.06/h). Destroy when finished.

**Why it works:** every resource name contains `var.env`, so dev/staging/prod never collide.

### Fixes vs your original
1. Added **root outputs** (originally nothing printed).
2. S3 bucket name now includes the AWS account id (bucket names are global).
3. DynamoDB attribute name uses `var.hash_key` instead of a hard-coded `"LockID"`.
4. AMI is looked up (no stale hard-coded ID).
5. Removed an unused `data "aws_vpc"` from the root.

### Next step: remove the repetition
Three nearly identical `module` blocks -> one block with `for_each` over a map (see
[`09-modules/examples/02-custom-module-aws`](../../09-modules/examples/02-custom-module-aws/)).
Theory: [Module 09](../../09-modules/README.md).
