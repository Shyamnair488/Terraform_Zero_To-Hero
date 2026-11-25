# Giving other people access to the cluster

Your original project did this with **two** manual steps - the `aws-auth` ConfigMap (`aws-auth-patch.yaml`) and a `ClusterRoleBinding`
(`eks-master-admin-binding.yaml`). The account ID and IAM user in your files were replaced by placeholders here.

| Method | When | How |
|---|---|---|
| **Access entries** (recommended, EKS API) | all new clusters | Terraform: `access_entries` / `admin_principal_arns` ([Option B](../../B-eks-with-modules/)) - no YAML |
| `aws-auth` ConfigMap (legacy) | old clusters | `kubectl apply -f aws-auth-patch.yaml` - **a typo can lock everyone out** |

`eks-master-admin-binding.yaml` binds the Kubernetes group `eks-master` to `cluster-admin`; it only matters if you map users into that group.
