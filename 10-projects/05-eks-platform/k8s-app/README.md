# Sample app - nginx with a custom page, served through a Network Load Balancer

Your manifests from the EKS project:

| File | What |
|---|---|
| `nginx-configmap.yaml` | custom `index.html` stored in a ConfigMap |
| `nginx-deployment.yaml` | 2 replicas, `nginx:1.25-alpine`, resource requests/limits, readiness + liveness probes, mounts the ConfigMap |
| `service.yaml` | `type: LoadBalancer` with NLB annotation -> AWS creates a load balancer |
| `examples/simple-deployment.yaml` | your first minimal deployment (do **not** apply together with `nginx-deployment.yaml` - same name) |

```bash
kubectl apply -f .                           # (not examples/ - kubectl apply -f . is non-recursive)
kubectl get deploy,po,svc
kubectl get svc nginx-service -w             # wait for EXTERNAL-IP (2-3 min)
curl http://$(kubectl get svc nginx-service -o jsonpath='{.status.loadBalancer.ingress[0].hostname}')
kubectl scale deploy nginx --replicas=4
kubectl delete -f .                          # ALWAYS before terraform destroy
```
> **Note:** the in-tree `aws-load-balancer-type: nlb` annotation provisions an NLB without extra controllers. For advanced ingress (ALB, IP targets) install the AWS Load Balancer Controller with Helm.
