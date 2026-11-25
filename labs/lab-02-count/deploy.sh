#!/usr/bin/env bash
# Terraform deployment script (bash) - same steps as the lab README
set -euo pipefail
terraform init
terraform workspace show
terraform fmt -recursive
terraform validate
terraform plan
terraform apply -auto-approve
