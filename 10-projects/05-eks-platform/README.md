# Project 05 - Amazon EKS platform with Terraform

> Build a production-style Kubernetes cluster on AWS: networking -> IAM -> cluster -> node group -> test with `kubectl` -> deploy an app.
> Based on your `terraform-eks-nginx` project, extended with a from-scratch version so you understand every moving part.

**Time:** 4-6 hours | **Cost:** about **$0.20-0.25 per hour** while running (control plane $0.10 + nodes + NAT). **Destroy when done.**

## Contents
[1. What is EKS and why it matters](#1-introduction-to-eks--why-its-important) | [2. Architecture](#2-architecture) |
[3. Networking](#3-setting-up-networking-for-eks) | [4. Deploy the cluster](#4-deploying-the-eks-cluster) |
[5. Using modules (`source =`)](#5-using-terraform-modules-for-deployment) | [6. Test & manage](#6-testing--managing-the-eks-cluster) |
[7. Destroy safely](#7-destroying-safely) | [8. Troubleshooting](#8-troubleshooting)

## 1. Introduction to EKS & why it's important

**Kubernetes (K8s)** runs and heals containers across many machines. **Amazon EKS** is AWS's managed Kubernetes:
AWS runs and patches the **control plane** (API server, etcd, scheduler) for high availability across 3 AZs; you manage the **worker nodes** and workloads.

| Why teams choose EKS | |
|---|---|
| Managed, HA control plane | no etcd backups or master patching |
| Deep AWS integration | IAM, VPC networking, ALB/NLB, EBS/EFS, CloudWatch |
| Standard Kubernetes | portable skills/tools (kubectl, Helm, Argo CD) |
| Scales | managed node groups, Karpenter, Fargate |
| Security | IAM Roles for Service Accounts / Pod Identity, private endpoints |

**Why Terraform for EKS?** A cluster is ~35 interdependent resources (VPC, subnets, route tables, IAM roles, security groups, cluster, node groups, add-ons).
Clicking it is slow and unrepeatable; Terraform makes it **reviewable, versioned and rebuildable** (dev/staging/prod identical).

## 2. Architecture

```mermaid
flowchart TB
    DEV["You: terraform + kubectl"] -->|"AWS API"| CP
    subgraph AWS["AWS account / region"]
      subgraph VPC["VPC 10.0.0.0/16"]
        subgraph PUB["Public subnets (AZ-a, AZ-b)"]
          IGW["Internet Gateway"]
          NAT["NAT Gateway"]
          NLB["Network Load Balancer<br/>(created by Service type=LoadBalancer)"]
        end
        subgraph PRIV["Private subnets (AZ-a, AZ-b)"]
          NG["Managed node group<br/>2 x t3.medium"]
          POD1["nginx pod"]
          POD2["nginx pod"]
        end
      end
      CP["EKS control plane (AWS-managed)"]
    end
    USER((Users)) --> NLB --> POD1 & POD2
    NG --- POD1 & POD2
    CP <-->|"kubelet / API"| NG
    NG -->|"pull images"| NAT --> IGW
```

Two ways to build it - do **A first (learn)**, then **B (ship)**:

| | [A - from scratch](A-eks-from-scratch/) | [B - with modules](B-eks-with-modules/) |
|---|---|---|
| Lines of Terraform | ~350 | ~150 |
| VPC | hand-written resources | `terraform-aws-modules/vpc/aws` |
| Cluster | `aws_eks_cluster` + node group + IAM | `terraform-aws-modules/eks/aws` |
| Best for | understanding | real projects |

```mermaid
flowchart LR
    VPC[VPC + subnets + routes] --> SG[Security groups]
    VPC --> IAM[IAM roles]
    SG --> CL[EKS cluster]
    IAM --> CL
    CL --> NG[Node group]
    NG --> ADD[Add-ons: vpc-cni, coredns, kube-proxy]
    ADD --> APP["kubectl apply: nginx app"]
```

## 3. Setting up networking for EKS

Implemented in [`A-eks-from-scratch/vpc.tf`](A-eks-from-scratch/vpc.tf) and [`security-groups.tf`](A-eks-from-scratch/security-groups.tf).

### 3.1 VPC, subnets and route tables
| Resource | Why |
|---|---|
| `aws_vpc` (`enable_dns_hostnames = true`) | private network; nodes need DNS names |
| 2+ **public** subnets | hold load balancers + NAT gateway; route `0.0.0.0/0` -> Internet Gateway |
| 2+ **private** subnets | hold worker nodes; route `0.0.0.0/0` -> NAT Gateway |
| Internet Gateway | VPC <-> internet |
| NAT Gateway (+ Elastic IP) | outbound-only internet for private nodes |
| Route tables + associations | decide what "public" and "private" mean |
| Subnet tags `kubernetes.io/role/elb` / `internal-elb` | tell Kubernetes where to create internet-facing / internal load balancers |

> EKS requires subnets in **at least two AZs**. "Public subnet" = has a route to an Internet Gateway. Nothing else.

*Your original project* put nodes in **public** subnets with no NAT (cheaper, less secure) - Option B can still do that with `-var enable_nat_gateway=false`.

### 3.2 Security groups
* EKS creates a **cluster security group** automatically for control-plane <-> node traffic.
* We add an **additional SG** that controls who can reach the API on 443 (`admin_cidr`).
* Node-to-node and node-to-control-plane rules are handled by the cluster SG; you rarely write those by hand.

### 3.3 IAM roles (in [`iam.tf`](A-eks-from-scratch/iam.tf))
| Role | Trusted service | Managed policies |
|---|---|---|
| **Cluster role** | `eks.amazonaws.com` | `AmazonEKSClusterPolicy` |
| **Node role** | `ec2.amazonaws.com` | `AmazonEKSWorkerNodePolicy`, `AmazonEKS_CNI_Policy`, `AmazonEC2ContainerRegistryReadOnly` |

A role needs two things: a **trust policy** (who can assume it) and **permission policies** (what it can do).

## 4. Deploying the EKS cluster

```bash
cd A-eks-from-scratch              # or B-eks-with-modules
terraform init
terraform plan -out=tfplan
terraform apply tfplan             # cluster ~10 min, node group ~5 min
```
Creating the cluster (`aws_eks_cluster`), the node group (`aws_eks_node_group` - min/desired/max, instance types, AL2023 AMI), and add-ons
(`vpc-cni`, `kube-proxy`, `coredns`) is in [`A/eks.tf`](A-eks-from-scratch/eks.tf).

## 5. Using Terraform modules for deployment

*(Your handwritten note: **`source =`**)*

The `source` argument in a `module` block tells Terraform **where to download the module code**:
```hcl
module "eks" {
  source  = "terraform-aws-modules/eks/aws"   # registry address: <namespace>/<name>/<provider>
  version = "~> 21.0"
  ...
}
module "vpc" { source = "terraform-aws-modules/vpc/aws" ... }
```
`terraform init` downloads both into `.terraform/modules/`. [Option B](B-eks-with-modules/main.tf) shows the full code: two modules replace ~250 lines of resources.
(See [Module 09](../../09-modules/README.md) for sources, versions and writing your own.)

## 6. Testing & managing the EKS cluster

### 6.1 Connect with `kubectl`
```bash
aws eks update-kubeconfig --region us-east-1 --name my-eks-cluster     # writes ~/.kube/config
kubectl config current-context
kubectl cluster-info
```
(Terraform also prints this exact command as the `configure_kubectl` output. Don't commit kubeconfig files - they hold cluster credentials; your zip's `kubeconfig.my-eks` was deliberately left out of this repo.)

### 6.2 Verify cluster health (health checklist; the `source =` note is covered in section 5)
```bash
../scripts/verify-cluster.sh my-eks-cluster us-east-1      # one-shot health report

# or manually
aws eks describe-cluster --name my-eks-cluster --query cluster.status     # ACTIVE
kubectl get nodes -o wide                                                  # all Ready
kubectl get pods -A                                                        # kube-system pods Running
kubectl get --raw='/readyz?verbose'                                        # API server checks
kubectl top nodes                                                          # needs metrics-server
kubectl describe node <name> | grep -A5 Conditions
```
```mermaid
flowchart LR
    S1["aws eks describe-cluster<br/>status = ACTIVE"] --> S2["kubectl get nodes<br/>Ready"] --> S3["kubectl get pods -A<br/>Running"] --> S4["deploy app<br/>curl LB URL"]
```

### 6.3 Deploy the sample app (your nginx manifests)
```bash
kubectl apply -f ../k8s-app/
kubectl get svc nginx-service -w          # wait for EXTERNAL-IP
curl http://<EXTERNAL-IP>                 # "Welcome to Nginx on EKS!"
kubectl scale deployment nginx --replicas=4
kubectl rollout status deployment/nginx
kubectl logs -l app=nginx --tail=20
```

### 6.4 Day-2 management with Terraform
| Task | How |
|---|---|
| Scale nodes | change `node_desired_size` / `max_size`, `terraform apply` |
| Upgrade Kubernetes | bump `kubernetes_version` one minor version at a time, apply; then upgrade node group |
| Add admins | `admin_principal_arns` (access entries) |
| Add add-ons | `addons = { ... }` (module) or `aws_eks_addon` |
| Cost saving | `capacity_type = "SPOT"`, smaller instances, destroy nights/weekends |

## 7. Destroying safely
```bash
kubectl delete -f ../k8s-app/          # 1. removes the AWS load balancer Kubernetes created
sleep 120                              # 2. let AWS finish deleting it
terraform destroy                      # 3. then destroy
../../../scripts/cleanup-check.sh      # 4. confirm no NAT gateways / EKS / LBs remain
```
Terraform does not know about the load balancer Kubernetes created, so skipping step 1 makes `destroy` hang on VPC/subnet deletion.

## 8. Troubleshooting
| Problem | Likely cause / fix |
|---|---|
| `kubectl: You must be logged in to the server (Unauthorized)` | your IAM identity has no access entry - add it via `admin_principal_arns` or use the identity that ran apply |
| Nodes stay `NotReady` / node group `CREATE_FAILED` | nodes can't reach the internet (no NAT / wrong route) or node role missing policies |
| `Unsupported argument: cluster_name` on the module | you pinned module v21 but copied v20 code (see the rename table in Option B) |
| `error creating EKS Cluster: ... subnets in at least two AZs` | `az_count` must be >= 2 |
| Service `EXTERNAL-IP` stuck `<pending>` | missing subnet tags, or no public subnet in the VPC |
| Destroy hangs on subnet/VPC | delete LoadBalancer services first (section 7) |
| Pods `Pending`: "Too many pods" | t3 instances have an ENI-based pod limit - use bigger nodes or enable prefix delegation |
