# Module 10 - Projects

> Real-world builds that combine everything from modules 01-09. Do them in this order.

| # | Project | Level | Cloud cost | What you practise |
|---|---|---|---|---|
| 01 | [EC2 + variables + outputs](01-ec2-variables-output/) | beginner | ~$0 | basic structure |
| 02 | [Web server with generated key pair](02-ec2-webserver-setup/) | beginner | ~$0.01/h | user data, tls, security groups |
| 03 | [React site on EC2 (Villa Haven)](03-static-site-on-ec2/) | intermediate | ~$0.02/h | templatefile, dynamic blocks, hardening |
| 04 | [GCP basics](04-gcp-basics/) | beginner | ~$0 | multi-cloud |
| 05 | [**EKS platform**](05-eks-platform/) | advanced | **~$0.20/h** | VPC, IAM, EKS, node groups, modules, kubectl |
| 06 | [**CI/CD with Terraform**](06-cicd-pipelines/) | advanced | ~$0 | GitHub Actions, Jenkins, GitLab CI, OIDC |
| 07 | [**Terraform + Ansible (multi-env)**](07-terraform-ansible/) | advanced | ~$0.05/h | provision + configure, dev/staging/prod |

Your 8 progressive practice projects live in [`../labs`](../labs/README.md).

```mermaid
flowchart LR
    A[01-04 EC2 + GCP] --> B[Labs 05-08<br/>modules, state, workspaces]
    B --> C[05 EKS]
    C --> D[06 CI/CD]
    D --> E[07 Ansible multi-env]
```

### Extra project ideas (no solution given - build them yourself!)
1. Static website on **S3 + CloudFront** with an ACM certificate and Route 53 record.
2. **Three-tier app**: ALB -> Auto Scaling Group -> RDS in private subnets (use the VPC module).
3. **Serverless API**: API Gateway + Lambda + DynamoDB.
4. Add **Prometheus + Grafana** to the EKS cluster with the Helm provider.
5. Turn project 03 into a module and deploy it to dev/staging/prod with workspaces.
