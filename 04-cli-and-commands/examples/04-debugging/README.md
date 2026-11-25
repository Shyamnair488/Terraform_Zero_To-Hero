# 04 - Debugging Terraform
1. Copy `broken-main.tf.txt` to a scratch folder as `main.tf`, run `terraform validate` and fix the errors one by one.
2. Compare with the fixed `main.tf` here.
3. Turn on logging:
```bash
export TF_LOG=DEBUG            # TRACE | DEBUG | INFO | WARN | ERROR
export TF_LOG_PATH=tf.log      # write to a file instead of the screen
terraform apply
unset TF_LOG TF_LOG_PATH
```
See the full debugging playbook in the [module README](../../README.md#5-debugging-terraform-issues).
