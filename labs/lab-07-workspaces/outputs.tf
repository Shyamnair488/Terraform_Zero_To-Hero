output "workspace" {
  value = terraform.workspace
}

output "website_url" {
  value = "http://${aws_instance.my_instance.public_ip}"
}

output "instance_type" {
  value = aws_instance.my_instance.instance_type
}
