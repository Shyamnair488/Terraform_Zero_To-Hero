# Lab 04 - `for_each`

> *Your note:* "Basic + variables + output + for_each"

```bash
terraform init && terraform apply
terraform state list        # aws_instance.my_instance["t3.micro"], ["t3.small"]  <- keys, not numbers
# remove "t3.micro" from the list and plan: ONLY that instance is destroyed
terraform destroy
```
`for_each` needs a **set or map**, so a list is wrapped in `toset()`. Compare the addresses with Lab 02's `[0] [1] [2]` indexes.
