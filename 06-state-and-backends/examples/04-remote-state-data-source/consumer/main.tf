# "App team" config: reads the producer's OUTPUTS through terraform_remote_state.
terraform {
  required_version = ">= 1.9.0"
}

data "terraform_remote_state" "network" {
  backend = "local" # with S3 this would be backend = "s3" and the same config as the producer's backend
  config = {
    path = "${path.module}/../producer/terraform.tfstate"
  }
}

output "i_deploy_into" {
  value = "${data.terraform_remote_state.network.outputs.vpc_id} using ${join(", ", data.terraform_remote_state.network.outputs.subnet_cidrs)}"
}
