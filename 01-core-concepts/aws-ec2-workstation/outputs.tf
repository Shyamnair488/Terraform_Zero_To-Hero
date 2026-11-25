output "instance_id" {
  value = aws_instance.workstation.id
}

output "public_ip" {
  value = aws_instance.workstation.public_ip
}

output "connect_with_ssm" {
  description = "Browser-free shell without SSH keys (needs the AWS CLI + session-manager-plugin)"
  value       = "aws ssm start-session --target ${aws_instance.workstation.id} --region ${var.region}"
}

output "connect_with_ssh" {
  value = var.key_name == null ? "SSH disabled (set key_name and ssh_cidr)" : "ssh -i ${var.key_name}.pem ec2-user@${aws_instance.workstation.public_ip}"
}
