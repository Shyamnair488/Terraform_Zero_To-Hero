output "ec2" {
  value = {
    instance_ids = aws_instance.my_instance[*].id
    public_ips   = aws_instance.my_instance[*].public_ip
    public_dns   = aws_instance.my_instance[*].public_dns
  }
}

output "s3" {
  value = {
    bucket_name = aws_s3_bucket.app.id
    arn         = aws_s3_bucket.app.arn
  }
}

output "dynamodb" {
  value = {
    table_name = aws_dynamodb_table.app.name
    arn        = aws_dynamodb_table.app.arn
  }
}
