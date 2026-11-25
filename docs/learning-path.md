# 8-week learning path (1-2 h/day)

```mermaid
gantt
    title Terraform Zero to Hero
    dateFormat  X
    axisFormat  Week %s
    section Foundations
    Core concepts + HCL           :0, 1
    Workflow, providers, CLI      :1, 2
    section Building
    Variables, state, backends    :2, 4
    Provisioners, workspaces      :4, 5
    Modules                       :5, 6
    section Projects
    EKS platform                  :6, 7
    CI/CD + Ansible multi-env     :7, 8
```

| Week | Study | Do | Done when you can... |
|---|---|---|---|
| 1 | [01](../01-core-concepts/README.md), [02](../02-hcl-in-depth/README.md) | install, first config, all 6 HCL examples, Lab 00 | explain declarative IaC and write a resource with `for_each` + conditionals |
| 2 | [03](../03-workflow-and-providers/README.md), [04](../04-cli-and-commands/README.md) | AWS provider lab, state/refactor lab, import lab | read a plan, rename with `moved`, import a bucket |
| 3 | [05](../05-variables-and-expressions/README.md) + Labs 01-04 | variables, outputs, dynamic blocks | build parameterised EC2 with outputs |
| 4 | [06](../06-state-and-backends/README.md) + Labs 06a/06b | S3 backend, locking demo, recovery test | explain & configure remote state |
| 5 | [07](../07-provisioners-and-user-data/README.md), [08](../08-workspaces-and-environments/README.md) + Lab 07 | user data, provisioners, workspaces | deploy dev+prod with workspaces |
| 6 | [09](../09-modules/README.md) + Labs 05, 08 | registry VPC, custom module, `terraform test` | publish-quality module |
| 7 | [10 / EKS](../10-projects/05-eks-platform/README.md) | build Option A, then B; deploy nginx | create, verify and destroy a cluster |
| 8 | [CI/CD](../10-projects/06-cicd-pipelines/README.md), [Ansible](../10-projects/07-terraform-ansible/README.md) | pipeline in your own repo, multi-env | PR-driven infra changes |

Daily rhythm: **read (20 min) -> run the example (30 min) -> break it on purpose (15 min) -> write 3 lines in your notes (5 min)**.
Finish with the [interview questions](interview-questions.md) and consider the **HashiCorp Certified: Terraform Associate** exam.

## Beyond this repo
Terragrunt, Terraform Stacks, Sentinel/OPA policies, Packer, Kubernetes + Helm provider, Vault, FinOps (Infracost), drift detection, Terratest.
