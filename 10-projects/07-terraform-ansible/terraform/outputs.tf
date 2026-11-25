output "web_ips" {
  value = aws_instance.web[*].public_ip
}

output "urls" {
  value = [for inst in aws_instance.web : "http://${inst.public_ip}"]
}

output "inventory_file" {
  value = local_file.inventory.filename
}

output "next_step" {
  value = "cd ../ansible && ansible-playbook -i inventories/${var.env}.ini site.yml"
}
