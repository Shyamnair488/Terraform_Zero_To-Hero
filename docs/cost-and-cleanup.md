# Cost control & cleanup (read before running AWS labs!)

> Terraform makes it easy to create real, billable infrastructure. A forgotten NAT gateway or EKS cluster costs real money.

## Approximate hourly costs (us-east-1, on-demand, check current pricing)
| Resource | ~Cost |
|---|---|
| t3.micro / t3.small / t3.medium | $0.0104 / $0.0208 / $0.0416 per hour |
| NAT Gateway | $0.045/h + $0.045/GB (**~$33/month idle**) |
| EKS control plane | $0.10/h (**~$73/month**) |
| Elastic IP not attached | small hourly charge |
| Network Load Balancer | ~$0.0225/h + LCU |
| S3, DynamoDB (on-demand), IAM, VPC, SG | ~ free at lab scale |

## Safety habits
1. **Budget alert** ($5) in AWS Billing before anything else.
2. `terraform destroy` at the end of **every** session. Then `./scripts/cleanup-check.sh`.
3. Tag everything (`default_tags`) so you can find leftovers in the console (Resource Groups / Cost Explorer).
4. Use a **sandbox account**, not production.
5. Prefer the offline examples (`random` / `local` providers) while learning syntax - $0.
6. Free-tier eligibility varies by account age/region - check which instance types are free for you.
7. Destroy order matters: app/Kubernetes objects -> workloads -> clusters -> networks -> state bucket (last).

## If something is stuck
```bash
terraform destroy                       # try again; read the error
terraform state list                    # what does Terraform still think exists?
AWS_REGION=us-east-1 ./scripts/cleanup-check.sh    # what is still billing?
```
Then delete leftovers in the console (EC2 -> Load Balancers / NAT Gateways / Elastic IPs; EKS; CloudFormation; S3 buckets must be emptied first).
