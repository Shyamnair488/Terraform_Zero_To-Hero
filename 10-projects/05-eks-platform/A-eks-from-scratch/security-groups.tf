# ---------------------------------------------------------------------------
# SECURITY GROUPS
# EKS automatically creates a "cluster security group" for control-plane <-> node traffic.
# This ADDITIONAL group controls who may reach the Kubernetes API (port 443) from outside.
# ---------------------------------------------------------------------------
resource "aws_security_group" "cluster_additional" {
  name_prefix = "${var.cluster_name}-api-"
  description = "Additional access to the EKS API endpoint"
  vpc_id      = aws_vpc.main.id

  tags = {
    Name = "${var.cluster_name}-api-sg"
  }
}

resource "aws_vpc_security_group_ingress_rule" "api_from_admin" {
  security_group_id = aws_security_group.cluster_additional.id
  description       = "Kubernetes API from admin network"
  cidr_ipv4         = var.admin_cidr
  from_port         = 443
  to_port           = 443
  ip_protocol       = "tcp"
}

resource "aws_vpc_security_group_ingress_rule" "api_from_vpc" {
  security_group_id = aws_security_group.cluster_additional.id
  description       = "Kubernetes API from inside the VPC"
  cidr_ipv4         = var.vpc_cidr
  from_port         = 443
  to_port           = 443
  ip_protocol       = "tcp"
}

resource "aws_vpc_security_group_egress_rule" "all_out" {
  security_group_id = aws_security_group.cluster_additional.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
}
