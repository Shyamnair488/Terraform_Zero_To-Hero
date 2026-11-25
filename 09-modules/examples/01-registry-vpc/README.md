# 01 - Using a registry module (VPC)
```bash
terraform init            # downloads the module into .terraform/modules/
terraform plan            # look: ~20 resources from ~25 lines of your code!
terraform apply
terraform destroy
```
Open `.terraform/modules/vpc/` to **read the module's source** - the best way to learn good Terraform.
Compare with the hand-written VPC in the [EKS project](../../../10-projects/05-eks-platform/A-eks-from-scratch/).
