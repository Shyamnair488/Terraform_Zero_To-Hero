output "bucket" {
  value = aws_s3_bucket.Remote_S3.id
}

output "dynamodb_table" {
  value = var.create_dynamodb_table ? aws_dynamodb_table.basic-dynamodb-table[0].name : null
}
