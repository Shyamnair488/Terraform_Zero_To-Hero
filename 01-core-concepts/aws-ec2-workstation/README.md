# Terraform workstation on AWS EC2

Creates an Amazon Linux 2023 instance with Terraform, git, jq, kubectl and the AWS CLI pre-installed,
plus an IAM role (so no access keys are ever copied to the box).

```bash
cd 01-core-concepts/aws-ec2-workstation
terraform init && terraform apply
# wait ~2 minutes for user_data, then:
aws ssm start-session --target $(terraform output -raw instance_id)
terraform version            # on the instance
git clone <this repo> && cd terraform-zero-to-hero
```

Clean up: `terraform destroy`.

> Why a role instead of `aws configure`? Credentials on disk can leak. The instance role gives
> **temporary** credentials that rotate automatically - the same pattern you will use in CI/CD.
