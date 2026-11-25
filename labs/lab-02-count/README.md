# Lab 02 - `count`

> *Your note:* "Basic + variables + output + count"

**Concepts:** [count](../../02-hcl-in-depth/README.md#6-loops), splat expressions `[*]`, `count.index`.

![count vs for_each](../../docs/assets/count-vs-foreach.gif)

```bash
terraform init && terraform apply                  # 3 instances (~$0.06/h)
terraform apply -var instance_count=1              # removes the highest indexes
terraform output ec2_output
terraform destroy
```
**Experiment:** SSH-less check - `terraform state list` shows `aws_instance.my_instance[0]`, `[1]`, `[2]`.
Set `instance_count = 2` and notice that `[2]` is the one destroyed.
