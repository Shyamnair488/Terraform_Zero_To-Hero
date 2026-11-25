# 06 - `for` expressions and splat
```bash
terraform init && terraform apply -auto-approve
```
Square brackets `[for ...]` produce a **list**; curly braces `{for k, v in ...}` produce a **map**. Add `if` to filter.
Do not confuse the **`for` expression** (transforms data) with **`for_each`** (creates resources).
