output "ec2_output" {
  value = {
    instance_id   = aws_instance.my_instance[*].id
    public_ip     = aws_instance.my_instance[*].public_ip
    instance_type = aws_instance.my_instance[*].instance_type
    volume_gb     = [for i in aws_instance.my_instance : i.root_block_device[0].volume_size]
  }
}
