# Terraform = PROVISION (servers, network, keys)  ->  writes an Ansible INVENTORY  ->  Ansible = CONFIGURE (software)
data "http" "my_ip" {
  url = "https://checkip.amazonaws.com"
}

data "aws_vpc" "default" {
  default = true
}

data "aws_ami" "al2023" {
  most_recent = true
  owners      = ["amazon"]
  filter {
    name   = "name"
    values = ["al2023-ami-2023.*-x86_64"]
  }
}

locals {
  prefix   = "tfans-${var.env}"
  ssh_cidr = coalesce(var.ssh_cidr, "${chomp(data.http.my_ip.response_body)}/32")
}

# ---- SSH key for Ansible ----
resource "tls_private_key" "ansible" {
  algorithm = "RSA"
  rsa_bits  = 4096
}

resource "aws_key_pair" "ansible" {
  key_name   = "${local.prefix}-key"
  public_key = tls_private_key.ansible.public_key_openssh
}

resource "local_sensitive_file" "pem" {
  content         = tls_private_key.ansible.private_key_pem
  filename        = "${path.module}/../ansible/keys/${var.env}.pem"
  file_permission = "0400"
}

# ---- Network access ----
resource "aws_security_group" "web" {
  name        = "${local.prefix}-web"
  description = "SSH (Ansible) from my IP + HTTP from anywhere"
  vpc_id      = data.aws_vpc.default.id
}

resource "aws_vpc_security_group_ingress_rule" "ssh" {
  security_group_id = aws_security_group.web.id
  cidr_ipv4         = local.ssh_cidr
  from_port         = 22
  to_port           = 22
  ip_protocol       = "tcp"
}

resource "aws_vpc_security_group_ingress_rule" "http" {
  security_group_id = aws_security_group.web.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 80
  to_port           = 80
  ip_protocol       = "tcp"
}

resource "aws_vpc_security_group_egress_rule" "all" {
  security_group_id = aws_security_group.web.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
}

# ---- Servers: bare Amazon Linux. NO user_data - Ansible configures them. ----
resource "aws_instance" "web" {
  count                       = var.instance_count
  ami                         = data.aws_ami.al2023.id
  instance_type               = var.instance_type
  key_name                    = aws_key_pair.ansible.key_name
  vpc_security_group_ids      = [aws_security_group.web.id]
  associate_public_ip_address = true

  tags = {
    Name = "${local.prefix}-web-${count.index + 1}"
    Role = "web"
  }

  lifecycle {
    # Guard rail: stops you applying prod.tfvars while in the dev workspace
    precondition {
      condition     = var.env == terraform.workspace
      error_message = "var.env (${var.env}) must equal the current workspace (${terraform.workspace}). Run: terraform workspace select -or-create ${var.env}"
    }
  }
}

# ---- Generate the Ansible inventory from Terraform's knowledge ----
resource "local_file" "inventory" {
  filename = "${path.module}/../ansible/inventories/${var.env}.ini"
  content = templatefile("${path.module}/inventory.tftpl", {
    env      = var.env
    hosts    = { for i, inst in aws_instance.web : "web-${i + 1}" => inst.public_ip }
    user     = "ec2-user"
    key_file = abspath(local_sensitive_file.pem.filename)
  })
}

# ---- Optional: Terraform triggers Ansible itself ----
resource "terraform_data" "ansible" {
  count = var.run_ansible ? 1 : 0

  # re-run when servers change or the playbook changes
  triggers_replace = [
    join(",", aws_instance.web[*].id),
    filemd5("${path.module}/../ansible/site.yml"),
  ]

  provisioner "local-exec" {
    working_dir = "${path.module}/../ansible"
    command     = "ansible-playbook -i inventories/${var.env}.ini site.yml"
  }

  depends_on = [local_file.inventory]
}
