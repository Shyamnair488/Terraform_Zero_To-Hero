# Hands-on labs (built from YOUR projects)

These eight labs are your `TWS_Projects_Test` Projects 1-8 (plus your Day-1 test and `remote-infra`), cleaned up and explained.
Do them **in order** - each one adds exactly one concept.

| Lab | Your note | Concept | Theory module | Cost |
|---|---|---|---|---|
| [00](lab-00-day1-s3-ec2/) | Day 1 test | resource, provider, init/plan/apply | [01](../01-core-concepts/README.md) | ~$0 |
| [01](lab-01-ec2-user-data/) | variable + output + user data | variables, outputs, user data | [05](../05-variables-and-expressions/README.md), [07](../07-provisioners-and-user-data/README.md) | $0.02/h |
| [02](lab-02-count/) | + count | `count`, splat | [02](../02-hcl-in-depth/README.md) | $0.06/h |
| [03](lab-03-conditional-expression/) | + conditional | `? :` | [02](../02-hcl-in-depth/README.md), [05](../05-variables-and-expressions/README.md) | $0.02/h |
| [04](lab-04-for-each/) | + for_each | `for_each`, for expression | [02](../02-hcl-in-depth/README.md) | $0.03/h |
| [05](lab-05-registry-module-vpc/) | module import | registry modules | [09](../09-modules/README.md) | $0 (NAT off) |
| [06a](lab-06a-remote-backend-bootstrap/) | remote-infra | S3 + DynamoDB | [06](../06-state-and-backends/README.md) | ~$0 |
| [06b](lab-06b-use-remote-backend/) | remote state | backend, recover state | [06](../06-state-and-backends/README.md) | $0.03/h |
| [07](lab-07-workspaces/) | workspaces + git | workspaces | [08](../08-workspaces-and-environments/README.md) | $0.02/h each |
| [08](lab-08-modules-multi-env/) | custom module | modules, multi-env | [09](../09-modules/README.md) | $0.06/h |

## Rules for every lab
1. `aws sts get-caller-identity` first.
2. `terraform plan` and **read it** before `apply`.
3. `terraform destroy` when done, then `./scripts/cleanup-check.sh`.
4. Each lab folder has its own `deploy.sh` (bash) and `deploy.ps1` (PowerShell) - the same sequence you wrote: init -> workspace show -> fmt -> validate -> plan -> apply.
5. Labs 01-04, 06b, 07 need your app repo to exist: `bootstrapscript.sh` clones `github.com/Shyamnair488/Avil-Milk`. Replace that URL with any Vite/React repo, or swap the script for a simple `echo "hi" > /var/www/html/index.html`.
