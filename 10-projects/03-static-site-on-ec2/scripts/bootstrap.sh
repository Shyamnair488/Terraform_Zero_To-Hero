#!/bin/bash
# EC2 bootstrap (user data) - Amazon Linux 2023
# Installs Apache + Node.js, builds the Vite/React app from GitHub, publishes it.
# Log: /var/log/user-data.log
set -euxo pipefail
exec > /var/log/user-data.log 2>&1

export HOME=/root
REPO_URL="${repo_url}"
APP_DIR="/opt/app"

# --- 1GB swap so the Vite build never runs out of memory ---
if ! swapon --show | grep -q swapfile; then
  dd if=/dev/zero of=/swapfile bs=1M count=1024
  chmod 600 /swapfile
  mkswap /swapfile
  swapon /swapfile
fi

# --- System update and packages ---
dnf update -y
dnf install -y git httpd

# --- Node.js 20 (required for the Vite build) ---
curl -fsSL https://rpm.nodesource.com/setup_20.x | bash -
dnf install -y nodejs

# --- Clone and build ---
rm -rf "$APP_DIR"
git clone --depth 1 "$REPO_URL" "$APP_DIR"
cd "$APP_DIR"

export NODE_OPTIONS="--max-old-space-size=1536"
npm install --no-audit --no-fund --legacy-peer-deps
npm run build

# Vite outputs to dist/ (some setups use build/)
if [ -d dist ]; then
  BUILD_DIR="dist"
elif [ -d build ]; then
  BUILD_DIR="build"
else
  echo "ERROR: no dist/ or build/ folder found after build"
  exit 1
fi

# --- Apache: serve the SPA (React Router fallback to index.html) ---
cat > /etc/httpd/conf.d/spa.conf <<'CONF'
<Directory "/var/www/html">
    Options -Indexes +FollowSymLinks
    AllowOverride None
    Require all granted
    FallbackResource /index.html
</Directory>
CONF

# --- Deploy build output ---
rm -rf /var/www/html/*
cp -r "$BUILD_DIR"/. /var/www/html/
chmod -R 755 /var/www/html
chown -R apache:apache /var/www/html

systemctl enable httpd
systemctl restart httpd

# --- Health check ---
curl -fsI http://localhost/ > /dev/null
echo "===== Deployment Completed Successfully ====="
