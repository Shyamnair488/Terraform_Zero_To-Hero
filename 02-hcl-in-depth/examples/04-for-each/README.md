# 04 - `for_each`
```bash
terraform init && terraform apply -auto-approve
# Now delete "bob" from the map and plan: ONLY bob's file is destroyed.
```
`for_each` accepts a **map** or a **set of strings** (use `toset(list)`). Items are addressed by **key**
(`local_file.user["alice"]`), so adding/removing one never disturbs the others.
It cannot be used with values that are only known after apply.
