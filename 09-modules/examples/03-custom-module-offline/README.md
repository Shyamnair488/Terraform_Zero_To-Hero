# 03 - Write a module, test it - all offline
```bash
terraform init && terraform apply -auto-approve
find out -type f
(cd modules/site && terraform init && terraform test)   # native testing
```
Try: set `blog = { pages = 50 }` -> the module's `validation` rejects it.
