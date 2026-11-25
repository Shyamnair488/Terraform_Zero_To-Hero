# Project 04 - Terraform on Google Cloud (GCP)

**Your Day 3 project.** Three tiny examples proving the workflow is identical on another cloud:

| Example | Folder | Cost |
|---|---|---|
| Storage bucket | this folder | ~$0 |
| VPC network | [`examples/vpc`](examples/vpc/) | $0 |
| Virtual machine (`e2-micro`) | [`examples/vm`](examples/vm/) | ~$0.01/h - destroy it |

```mermaid
flowchart LR
    TF[Terraform] -->|provider google| GCP[(Google Cloud)]
    TF -->|provider aws| AWS[(AWS)]
```

## Prerequisites
* A GCP project with billing enabled; Terraform and the `gcloud` CLI installed.
* Authenticate: `gcloud auth application-default login`

## Run (from any one folder)
```bash
terraform init
terraform plan  -var project_id=YOUR_PROJECT_ID -var bucket_name=YOUR_UNIQUE_NAME   # (examples need only project_id)
terraform apply -var project_id=YOUR_PROJECT_ID -var bucket_name=YOUR_UNIQUE_NAME
terraform destroy -var project_id=YOUR_PROJECT_ID -var bucket_name=YOUR_UNIQUE_NAME
```
Run **one example folder at a time**. Compare with AWS: `google_storage_bucket` ~ `aws_s3_bucket`, `google_compute_network` ~ `aws_vpc`, `google_compute_instance` ~ `aws_instance`.
