output "VPC_Output" {
  value = {
    VPC_ID             = module.vpc.vpc_id
    VPC_CIDR           = module.vpc.vpc_cidr_block
    VPC_Public_Subnets = module.vpc.public_subnets
  }
}
