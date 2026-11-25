resource "aws_dynamodb_table" "app" {
  name         = "${var.dynamodb_table_name}-DynamoDB-Table-${var.env}"
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = var.hash_key

  attribute {
    name = var.hash_key # fixed: your original hard-coded "LockID" here, which breaks if hash_key changes
    type = "S"
  }

  tags = {
    Name = "${var.dynamodb_table_name}-DynamoDB-Table"
    Env  = var.env
  }
}
