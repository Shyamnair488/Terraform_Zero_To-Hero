# Terraform interview questions (with short answers)

## Basics
1. **What is Terraform?** Declarative IaC tool that provisions infrastructure through provider APIs from HCL files.
2. **Declarative vs imperative?** Declare end state vs list steps. Terraform computes the steps.
3. **Terraform vs Ansible / CloudFormation?** Provisioning vs configuration; multi-cloud + registry vs AWS-only with managed state ([module 01](../01-core-concepts/README.md)).
4. **Explain init / plan / apply / destroy.** Setup plugins+backend / preview diff / execute / delete all managed resources.
5. **What is a provider?** Plugin translating resources to API calls; pinned in `required_providers` + lock file.
6. **Resource vs data source?** Create/manage vs read-only lookup.

## State
7. **Why is state needed?** Maps config to real IDs, stores attributes/dependencies, enables diffs.
8. **Where do you store state in a team?** Remote backend (S3 + locking, HCP Terraform), encrypted + versioned, never in git.
9. **How does locking work in S3?** `use_lockfile` (native `.tflock`, Terraform >= 1.10) or DynamoDB table with `LockID` (deprecated).
10. **State is corrupted/lost. What now?** Restore previous S3 version; or rebuild with `import`. Always keep versioning.
11. **How do you rename a resource without recreating it?** `moved` block or `terraform state mv`.
12. **How to adopt existing resources?** `import` block / `terraform import`; `-generate-config-out`.
13. **Are secrets safe in state?** No - plain text. Encrypt, restrict, use ephemeral/write-only values and secret managers.
14. **What is drift and how do you detect it?** Out-of-band changes; `plan -refresh-only`, scheduled plans (`-detailed-exitcode`), HCP drift detection.

## Language
15. **count vs for_each?** Index-based copies vs key-based; `for_each` is stable when items are removed from the middle.
16. **What are meta-arguments?** `depends_on, count, for_each, provider, lifecycle`.
17. **lifecycle options?** `create_before_destroy, prevent_destroy, ignore_changes, replace_triggered_by, precondition/postcondition`.
18. **Variable precedence?** default < `TF_VAR_` env < `terraform.tfvars` < `*.auto.tfvars` < `-var-file`/`-var`.
19. **locals vs variables vs outputs?** Internal helpers / inputs / return values.
20. **What is a dynamic block?** Generates repeated nested blocks from a collection.
21. **How do you create an optional resource?** `count = var.enabled ? 1 : 0`.
22. **What is `terraform_remote_state`?** Reads another configuration's outputs.
23. **Implicit vs explicit dependency?** References create implicit; `depends_on` explicit.
24. **sensitive = true does what?** Hides values in CLI output only.

## Modules & environments
25. **What is a module / why use one?** Reusable folder of code; DRY, standards, testing.
26. **How do you version modules?** Registry `version`, git tags `?ref=v1.2.0`.
27. **Workspaces vs directories vs accounts?** [module 08](../08-workspaces-and-environments/README.md) comparison table.
28. **How do you pass different configs to dev/prod?** tfvars files, per-env root modules calling shared modules.
29. **Should modules contain provider blocks?** No - only `required_providers`; callers configure providers.

## Provisioners & EC2
30. **Why are provisioners a last resort?** Not in plan, run once, not idempotent, failure = tainted.
31. **What is user data?** Boot-time script run by cloud-init once; use `user_data_replace_on_change` to apply changes.
32. **local-exec vs remote-exec vs file?** Local command / remote command / upload file.

## CI/CD & operations
33. **How do you run Terraform in CI safely?** Remote state + lock, OIDC creds, saved plan, approval gate, pinned versions.
34. **How do you test Terraform?** `fmt`, `validate`, `tflint`, `checkov/trivy`, `terraform test`, Terratest, plan review.
35. **A `plan` wants to destroy a production DB. What do you do?** Stop. Check `-/+` reason (`forces replacement`), use `prevent_destroy`, `ignore_changes`, or `moved`.
36. **How do you upgrade provider versions safely?** Read upgrade guide, bump constraint, `init -upgrade`, review plan in a non-prod env first.

## EKS
37. **Components of an EKS deployment?** VPC (2+ AZ subnets), IAM roles (cluster, node), cluster, node group, add-ons, access config.
38. **Why delete Kubernetes LoadBalancer Services before `terraform destroy`?** Terraform doesn't know about the AWS LB the controller created; it blocks VPC deletion.
39. **How do you give a user kubectl access?** EKS access entries (Terraform `access_entries`) or legacy `aws-auth`.
40. **Terraform + Ansible?** Terraform provisions + outputs inventory; Ansible configures.

## Scenario drills
* Your teammate and you ran `apply` at the same time. What prevented corruption? *(state lock)*
* `terraform plan` shows changes you didn't make. *(drift, provider default changes, `timestamp()`, unordered sets)*
* You need 3 environments with different sizes but identical architecture. *(module + tfvars/`for_each`)*
* Pipeline needs AWS access without secrets. *(OIDC role)*
