# Lab 03 - Conditional expression

> *Your note:* "Basic + variables + output + Conditional Expression"

```bash
terraform init
terraform apply                       # env=Dev  -> 8 GB disk
terraform apply -var env=Prod         # env=Prod -> 12 GB disk  (plan shows the in-place change/replacement)
terraform output ec2_output
terraform destroy
```
`var.env == "Prod" ? 12 : 8` is the whole lesson. Try adding a third tier: `var.env == "Prod" ? 12 : (var.env == "Staging" ? 10 : 8)`.
See also [`02-hcl-in-depth/examples/05-conditionals`](../../02-hcl-in-depth/examples/05-conditionals/).
