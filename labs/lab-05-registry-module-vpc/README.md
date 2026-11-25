# Lab 05 - Using a registry module (VPC)

> *Your note:* "module import"

```bash
terraform init            # watch it download terraform-aws-modules/vpc/aws into .terraform/modules
terraform plan            # ~20 resources from 20 lines of code
terraform apply
terraform output
terraform destroy
```
**Cost warning:** with `enable_nat_gateway=true` this bills ~$32/month. Your original code enabled it by default - now it is opt-in:
`terraform apply -var enable_nat_gateway=true`.

Read the full explanation in [Module 09](../../09-modules/README.md#2-using-prebuilt-modules-from-the-terraform-registry).
