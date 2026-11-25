# 01 - The Write -> Plan -> Apply loop (hands-on)

```bash
terraform init                                 # 1. once per folder (and after adding providers/modules)
terraform plan                                 # 2. preview: "Plan: 1 to add"
terraform plan -out=tfplan                     #    save the plan so apply does EXACTLY this
terraform show tfplan                          #    human-readable saved plan
terraform apply tfplan                         # 3. apply the saved plan (no prompt)

# change something -> see an in-place update (~)
terraform apply -var 'message=version 2'

# change what forces replacement -> -/+
terraform apply -var 'message=version 3' -replace=local_file.note

terraform destroy                              # clean up
```

Read the symbols in a plan:

| Symbol | Meaning |
|---|---|
| `+` | create |
| `-` | destroy |
| `~` | update in place |
| `-/+` | destroy and re-create (replacement) |
| `<=` | data source will be read |

![workflow](../../../docs/assets/workflow.gif)
