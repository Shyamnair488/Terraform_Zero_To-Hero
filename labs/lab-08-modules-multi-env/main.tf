# One reusable module (./infra-app), called three times with different inputs.
module "dev-infr" {
  source              = "./infra-app"
  env                 = "dev"
  bucket_name         = "infra-app-bucket"
  aws_instance_type   = "t3.micro"
  instance_count      = 1
  aws_ami             = null # null = latest Amazon Linux 2023
  dynamodb_table_name = "infra-app"
  hash_key            = "LockID"
}

module "prod-infr" {
  source              = "./infra-app"
  env                 = "prod"
  bucket_name         = "infra-app-bucket"
  aws_instance_type   = "t3.micro"
  instance_count      = 2
  aws_ami             = null
  dynamodb_table_name = "infra-app"
  hash_key            = "LockID"
}

module "staging-infr" {
  source              = "./infra-app"
  env                 = "staging"
  bucket_name         = "infra-app-bucket"
  aws_instance_type   = "t3.small"
  instance_count      = 1
  aws_ami             = null
  dynamodb_table_name = "infra-app"
  hash_key            = "LockID"
}
