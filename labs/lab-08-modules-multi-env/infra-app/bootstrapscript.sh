#!/bin/bash
# EC2 user data (runs ONCE as root at first boot). Log: /var/log/user-data.log
# Builds the Vite/React app from YOUR GitHub repo and serves it with Apache.
exec > /var/log/user-data.log 2>&1
set -euxo pipefail
export HOME=/root

# 1 GB swap: a t3.micro/t3.small has little RAM and `npm run build` can be killed without it
if ! swapon --show | grep -q swapfile; then
  dd if=/dev/zero of=/swapfile bs=1M count=1024
  chmod 600 /swapfile
  mkswap /swapfile
  swapon /swapfile
fi

# Update system and install required packages
yum update -y
yum install -y git httpd

# Install Node.js (required for the Vite build)
curl -fsSL https://rpm.nodesource.com/setup_20.x | bash -
yum install -y nodejs

# Start Apache server
systemctl start httpd
systemctl enable httpd

# Clone your repository
cd /home/ec2-user
git clone https://github.com/Shyamnair488/Avil-Milk.git
cd Avil-Milk

# Install dependencies and build the Vite React project
npm install
npm run build

# Deploy build output to Apache
rm -rf /var/www/html/*
cp -r dist/* /var/www/html/
chmod -R 755 /var/www/html
chown -R apache:apache /var/www/html
systemctl restart httpd

echo "===== Deployment Completed Successfully ====="
