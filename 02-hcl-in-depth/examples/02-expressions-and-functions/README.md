# 02 - Expressions and built-in functions
```bash
terraform init
terraform apply -auto-approve      # prints every output
terraform console                  # interactive playground
> upper("hello")
> cidrsubnet("10.0.0.0/16", 8, 2)
> [for x in [1,2,3] : x * 2]
> exit
```
Terraform has **no user-defined functions** - only built-ins ([full list](https://developer.hashicorp.com/terraform/language/functions)).
