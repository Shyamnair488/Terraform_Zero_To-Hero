# Your DynamoDB lock table (the classic locking method).
# Terraform >= 1.10 can lock with S3 alone (use_lockfile = true), so this table is optional.
resource "aws_dynamodb_table" "basic-dynamodb-table" {
  count        = var.create_dynamodb_table ? 1 : 0
  name         = var.dynamodb_table_name
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "LockID"

  attribute {
    name = "LockID"
    type = "S"
  }

  tags = {
    Name = var.dynamodb_table_name
  }
}
