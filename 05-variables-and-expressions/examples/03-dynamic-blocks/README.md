# 03 - Dynamic blocks
```bash
terraform init && terraform plan          # count the ingress blocks in the plan
terraform apply -var enable_ssh=true      # a 4th rule appears
terraform destroy
```
Inside `dynamic "ingress"` the iterator is named after the block (`ingress.key`, `ingress.value`). Rename it with `iterator = rule`.
Don't overuse: if you only have 2 fixed rules, plain nested blocks are easier to read.
