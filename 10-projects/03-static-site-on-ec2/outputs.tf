output "instance_id" {
  description = "EC2 instance ID"
  value       = aws_instance.web.id
}

output "public_ip" {
  description = "Public IP address of the web server"
  value       = aws_instance.web.public_ip
}

output "public_dns" {
  description = "Public DNS name of the web server"
  value       = aws_instance.web.public_dns
}

output "website_url" {
  description = "Open this URL in your browser (ready ~3-5 minutes after apply)"
  value       = "http://${aws_instance.web.public_ip}"
}

output "ssh_command" {
  description = "SSH command (only when key_name is set)"
  value       = var.key_name != null ? "ssh -i ${var.key_name}.pem ec2-user@${aws_instance.web.public_ip}" : "SSH disabled - set key_name to enable"
}

output "security_group_id" {
  description = "Security group ID"
  value       = aws_security_group.web.id
}

output "ami_id" {
  description = "AMI used (Amazon Linux 2023)"
  value       = data.aws_ami.al2023.id
}

output "region" {
  description = "AWS region"
  value       = var.aws_region
}
