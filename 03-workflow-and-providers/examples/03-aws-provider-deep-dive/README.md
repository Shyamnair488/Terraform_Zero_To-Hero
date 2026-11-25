# 03 - AWS provider deep dive
**Needs:** AWS credentials (`aws sts get-caller-identity` must work). **Cost:** ~$0.

```bash
terraform init && terraform apply
terraform output
terraform destroy
```
What to notice:
* `default_tags` - look at `primary_tags_all` in the output.
* **Alias** `aws.secondary` lets one configuration manage two regions.
* **Data sources** (`aws_ami`, `aws_availability_zones`) replace hard-coded IDs that go stale.
* S3 hardening is split into separate resources (`..._versioning`, `..._public_access_block`) in AWS provider v4+.
* In provider v6 many resources gained a per-resource `region` argument - see the provider upgrade guide.
