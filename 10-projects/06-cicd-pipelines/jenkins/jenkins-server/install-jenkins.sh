#!/bin/bash
exec > /var/log/user-data.log 2>&1
set -x
dnf install -y git jq unzip dnf-plugins-core java-17-amazon-corretto-headless fontconfig

# Jenkins LTS
curl -fsSLo /etc/yum.repos.d/jenkins.repo https://pkg.jenkins.io/redhat-stable/jenkins.repo
rpm --import https://pkg.jenkins.io/redhat-stable/jenkins.io-2023.key
dnf install -y jenkins
systemctl enable --now jenkins

# Terraform
curl -fsSLo /etc/yum.repos.d/hashicorp.repo https://rpm.releases.hashicorp.com/AmazonLinux/hashicorp.repo
dnf install -y terraform

echo "Jenkins + Terraform installed"
