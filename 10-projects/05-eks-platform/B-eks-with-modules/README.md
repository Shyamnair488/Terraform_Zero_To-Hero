# Option B - EKS with Terraform modules (your project, upgraded)

Your original `terraform-eks-nginx` used a hand-made public-only VPC and `terraform-aws-modules/eks/aws` **v20.8.4**.
This version uses two registry modules - **VPC** and **EKS** - and is the style used in real teams.

```hcl
module "eks" {
  source  = "terraform-aws-modules/eks/aws"   # <-- "source =" : where Terraform downloads the module from
  version = "~> 21.0"                          # <-- pinned
  ...
}
```

## What changed (v20 -> v21 cheat sheet)
| Your v20 code | v21 code |
|---|---|
| `cluster_name` | `name` |
| `cluster_version` | `kubernetes_version` |
| `cluster_endpoint_public_access` | `endpoint_public_access` |
| `cluster_endpoint_private_access` | `endpoint_private_access` |
| `eks_managed_node_group_defaults { instance_type }` | `instance_types = [...]` (a list) on the node group |
| AWS provider `< 6.0` | AWS provider `~> 6.0` |
| manual `aws-auth` ConfigMap patch + RBAC binding | **access entries** (`enable_cluster_creator_admin_permissions`, `access_entries`) |
| custom VPC resources | `terraform-aws-modules/vpc/aws` |

> Old blog posts and ChatGPT answers still show v20 arguments. Always read the module's *Inputs* tab for the version you pin.

## Run
```bash
terraform init
terraform plan -out=tfplan
terraform apply tfplan                  # 12-18 min
$(terraform output -raw configure_kubectl)
kubectl get nodes
```
Cheapest mode (your original behaviour, no NAT, nodes in public subnets): `terraform apply -var enable_nat_gateway=false`.
Add yourself/teammates as admins: `-var 'admin_principal_arns=["arn:aws:iam::<ACCOUNT_ID>:user/<NAME>"]'`.

Then deploy the sample app: [`../k8s-app`](../k8s-app/) and verify with [`../scripts/verify-cluster.sh`](../scripts/verify-cluster.sh).

**Destroy order:** `kubectl delete -f ../k8s-app/` -> wait ~2 min -> `terraform destroy`.
