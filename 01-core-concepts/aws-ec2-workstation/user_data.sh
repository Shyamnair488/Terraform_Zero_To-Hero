#!/bin/bash
# Runs once as root at first boot. Log: /var/log/user-data.log
exec > /var/log/user-data.log 2>&1
set -x
dnf install -y git jq unzip dnf-plugins-core
dnf config-manager --add-repo https://rpm.releases.hashicorp.com/AmazonLinux/hashicorp.repo || \
  curl -fsSL https://rpm.releases.hashicorp.com/AmazonLinux/hashicorp.repo -o /etc/yum.repos.d/hashicorp.repo
dnf install -y terraform
# kubectl
KV="$(curl -fsSL https://dl.k8s.io/release/stable.txt)"
curl -fsSLo /usr/local/bin/kubectl "https://dl.k8s.io/release/${KV}/bin/linux/amd64/kubectl"
chmod +x /usr/local/bin/kubectl
# helpful aliases for ec2-user
cat >> /home/ec2-user/.bashrc <<'RC'
alias tf=terraform
alias k=kubectl
complete -C /usr/bin/terraform terraform
RC
echo "Terraform workstation ready" > /etc/motd
