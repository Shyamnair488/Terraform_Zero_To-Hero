output "vpc_output" {
  value = {
    vpc_id          = module.vpc.vpc_id
    vpc_cidr        = module.vpc.vpc_cidr_block
    public_subnets  = module.vpc.public_subnets
    private_subnets = module.vpc.private_subnets
    nat_public_ips  = module.vpc.nat_public_ips
  }
}
