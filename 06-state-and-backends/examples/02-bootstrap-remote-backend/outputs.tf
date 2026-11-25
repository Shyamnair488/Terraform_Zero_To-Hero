output "bucket_name" {
  value = aws_s3_bucket.state.id
}

output "dynamodb_table_name" {
  value = var.create_dynamodb_table ? aws_dynamodb_table.lock[0].name : null
}

output "backend_snippet" {
  description = "Paste into backend.hcl (see ../03-use-remote-backend)"
  value       = <<-EOT
    bucket       = "${aws_s3_bucket.state.id}"
    key          = "demo/terraform.tfstate"
    region       = "${var.region}"
    encrypt      = true
    use_lockfile = true
    %{if var.create_dynamodb_table~}
    # legacy (deprecated) DynamoDB locking - you can enable BOTH while migrating:
    # dynamodb_table = "${aws_dynamodb_table.lock[0].name}"
    %{endif~}
  EOT
}
