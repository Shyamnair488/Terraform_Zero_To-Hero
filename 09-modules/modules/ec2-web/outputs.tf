output "instance_id" {
  description = "ID of the EC2 instance"
  value       = aws_instance.this.id
}

output "public_ip" {
  description = "Public IP address"
  value       = aws_instance.this.public_ip
}

output "private_ip" {
  description = "Private IP address"
  value       = aws_instance.this.private_ip
}

output "security_group_id" {
  description = "Security group attached to the instance"
  value       = aws_security_group.this.id
}

output "url" {
  description = "HTTP URL of the web server"
  value       = "http://${aws_instance.this.public_ip}"
}
