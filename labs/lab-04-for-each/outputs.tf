output "ec2_output" {
  description = "Map keyed by instance id (a for expression over for_each results)"
  value = {
    for instance in aws_instance.my_instance : instance.id => {
      public_ip     = instance.public_ip
      private_ip    = instance.private_ip
      instance_type = instance.instance_type
      ami           = instance.ami
      tags          = instance.tags
    }
  }
}
