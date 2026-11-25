# Windows (run in an elevated PowerShell). Requires winget (built into Windows 10/11).
winget install --id Hashicorp.Terraform -e
winget install --id Amazon.AWSCLI -e
winget install --id Kubernetes.kubectl -e
winget install --id Git.Git -e
Write-Host "Restart the terminal, then run: terraform version; aws --version; kubectl version --client"
