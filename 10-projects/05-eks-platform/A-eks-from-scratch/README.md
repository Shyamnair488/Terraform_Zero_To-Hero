# Option A - EKS from scratch (raw resources)

Everything is written out by hand so you see **every** piece: VPC, subnets, route tables, gateways, security group, IAM roles, cluster, node group, add-ons.
Use it to *understand* EKS; use [Option B (modules)](../B-eks-with-modules/) to *ship* EKS.

```mermaid
flowchart TB
    subgraph VPC["VPC 10.0.0.0/16"]
      subgraph PUB["Public subnets (2 AZs)"]
        IGW[Internet Gateway]
        NAT[NAT Gateway]
        LB["Load balancers (Service type=LoadBalancer)"]
      end
      subgraph PRIV["Private subnets (2 AZs)"]
        N1["Node (EC2)"]
        N2["Node (EC2)"]
      end
    end
    CP["EKS control plane<br/>(AWS-managed)"] --- N1 & N2
    N1 & N2 --> NAT --> IGW --> NET((Internet))
    LB --> N1 & N2
    ROLE1["IAM cluster role"] -.-> CP
    ROLE2["IAM node role"] -.-> N1 & N2
```

## Files
| File | Teaches |
|---|---|
| `vpc.tf` | VPC, public/private subnets (`cidrsubnet`, `count`), IGW, NAT, route tables + associations, Kubernetes subnet tags |
| `security-groups.tf` | extra security group for the API endpoint, ingress/egress rule resources |
| `iam.tf` | IAM roles, `aws_iam_policy_document`, `for_each` policy attachments |
| `eks.tf` | `aws_eks_cluster`, `aws_eks_node_group`, add-ons, `depends_on`, `lifecycle` |
| `outputs.tf` | `configure_kubectl` command |

## Run
```bash
terraform init
terraform plan -out=tfplan             # ~35 resources
terraform apply tfplan                 # EKS takes 12-18 minutes
$(terraform output -raw configure_kubectl)
kubectl get nodes
```
**Destroy correctly (important!):** delete Kubernetes Services of type LoadBalancer **first** (`kubectl delete -f ../k8s-app/`), wait for the load balancer to disappear, **then** `terraform destroy`. Otherwise AWS-created ENIs/LBs block deletion of the VPC.

**Cost:** control plane $0.10/h + 2 x t3.medium ~ $0.083/h + NAT ~ $0.045/h = **~ $0.23/h**. Don't leave it running.
