# Your original had no root outputs, so you could not see anything after apply!
output "dev" {
  value = {
    ec2      = module.dev-infr.ec2
    s3       = module.dev-infr.s3
    dynamodb = module.dev-infr.dynamodb
  }
}

output "staging" {
  value = {
    ec2      = module.staging-infr.ec2
    s3       = module.staging-infr.s3
    dynamodb = module.staging-infr.dynamodb
  }
}

output "prod" {
  value = {
    ec2      = module.prod-infr.ec2
    s3       = module.prod-infr.s3
    dynamodb = module.prod-infr.dynamodb
  }
}
