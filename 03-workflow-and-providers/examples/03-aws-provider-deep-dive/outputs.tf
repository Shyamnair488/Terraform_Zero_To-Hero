output "account_id" {
  value = data.aws_caller_identity.me.account_id
}

output "current_region" {
  value = data.aws_region.current.region
}

output "azs" {
  value = data.aws_availability_zones.available.names
}

output "latest_al2023_ami" {
  value = data.aws_ami.al2023.id
}

output "buckets" {
  value = {
    primary   = aws_s3_bucket.primary.id
    secondary = aws_s3_bucket.secondary.id
  }
}

output "primary_tags_all" {
  description = "tags_all = resource tags + provider default_tags"
  value       = aws_s3_bucket.primary.tags_all
}
