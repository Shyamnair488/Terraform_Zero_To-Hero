#!/usr/bin/env bash
# Install Terraform + AWS CLI + kubectl on Ubuntu/Debian or Amazon Linux / RHEL family.
set -euo pipefail
if command -v apt-get >/dev/null; then
  sudo apt-get update -y && sudo apt-get install -y gnupg software-properties-common curl unzip git jq
  wget -O- https://apt.releases.hashicorp.com/gpg | sudo gpg --dearmor -o /usr/share/keyrings/hashicorp-archive-keyring.gpg
  echo "deb [signed-by=/usr/share/keyrings/hashicorp-archive-keyring.gpg] https://apt.releases.hashicorp.com $(lsb_release -cs) main" | sudo tee /etc/apt/sources.list.d/hashicorp.list
  sudo apt-get update -y && sudo apt-get install -y terraform
else
  sudo yum install -y yum-utils git jq unzip
  sudo yum-config-manager --add-repo https://rpm.releases.hashicorp.com/AmazonLinux/hashicorp.repo
  sudo yum -y install terraform
fi
# AWS CLI v2
if ! command -v aws >/dev/null; then
  curl -fsSL "https://awscli.amazonaws.com/awscli-exe-linux-$(uname -m).zip" -o /tmp/awscliv2.zip
  unzip -q /tmp/awscliv2.zip -d /tmp && sudo /tmp/aws/install
fi
# kubectl (latest stable)
if ! command -v kubectl >/dev/null; then
  KV="$(curl -fsSL https://dl.k8s.io/release/stable.txt)"
  ARCH=$([ "$(uname -m)" = "aarch64" ] && echo arm64 || echo amd64)
  curl -fsSLo /tmp/kubectl "https://dl.k8s.io/release/${KV}/bin/linux/${ARCH}/kubectl"
  sudo install -m 0755 /tmp/kubectl /usr/local/bin/kubectl
fi
terraform version; aws --version; kubectl version --client
