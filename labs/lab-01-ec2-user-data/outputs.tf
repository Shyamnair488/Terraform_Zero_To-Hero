output "instance_public_ip" {
  description = "Open this URL in the browser ~3-5 minutes after apply"
  value       = "http://${aws_instance.my_instance.public_ip}"
}

output "ec2_output" {
  value = {
    instance_id   = aws_instance.my_instance.id
    public_ip     = aws_instance.my_instance.public_ip
    private_ip    = aws_instance.my_instance.private_ip
    instance_type = aws_instance.my_instance.instance_type
  }
}
