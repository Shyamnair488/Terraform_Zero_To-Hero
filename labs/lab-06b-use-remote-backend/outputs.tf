output "ec2_output" {
  value = {
    for instance in aws_instance.my_instance : instance.id => {
      public_ip     = instance.public_ip
      instance_type = instance.instance_type
    }
  }
}
