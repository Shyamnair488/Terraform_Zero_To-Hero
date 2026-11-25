#!/usr/bin/env bash
# macOS (Homebrew)
set -euo pipefail
brew tap hashicorp/tap
brew install hashicorp/tap/terraform awscli kubernetes-cli jq
terraform version; aws --version; kubectl version --client
