# 02 - Providers, versions and aliases
```bash
terraform init            # watch it download random, local and time
cat .terraform.lock.hcl   # exact versions + checksums chosen. COMMIT THIS FILE.
terraform providers       # tree of providers used
terraform apply -auto-approve
terraform init -upgrade   # re-resolve to the newest versions allowed by your constraints
```

| Constraint | Allows |
|---|---|
| `= 3.6.0` | exactly that |
| `>= 3.6` | anything newer (risky) |
| `~> 3.6` | `>= 3.6, < 4.0` (recommended) |
| `~> 3.6.1` | `>= 3.6.1, < 3.7.0` |
