# 03 - `count`
```bash
terraform init && terraform apply -auto-approve
terraform apply -var server_count=5 -auto-approve   # adds 2
terraform apply -var server_count=2 -auto-approve   # removes the HIGHEST indexes
```
![count vs for_each](../../../docs/assets/count-vs-foreach.gif)

`count` is great for **identical copies** and for **on/off switches** (`count = var.enabled ? 1 : 0`).
Its weakness: resources are tracked by **position**, so removing an item from the *middle* of a list shifts everything after it. Use `for_each` ([04](../04-for-each)) for that.
