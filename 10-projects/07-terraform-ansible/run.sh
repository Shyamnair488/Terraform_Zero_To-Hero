#!/usr/bin/env bash
# Usage: ./run.sh <dev|staging|prod> [apply|destroy]
# One command = Terraform workspace + tfvars + Ansible for that environment.
set -euo pipefail
ENV="${1:?usage: $0 <dev|staging|prod> [apply|destroy]}"
ACTION="${2:-apply}"
cd "$(dirname "$0")/terraform"

terraform init -input=false
terraform workspace select -or-create "$ENV"      # separate STATE per environment

if [ "$ACTION" = "destroy" ]; then
  terraform destroy -var-file="envs/${ENV}.tfvars" -auto-approve
  exit 0
fi

terraform apply -var-file="envs/${ENV}.tfvars" -auto-approve   # 1) servers + inventory file
cd ../ansible
ansible-playbook -i "inventories/${ENV}.ini" site.yml           # 2) configure them
cd ../terraform && terraform output urls
