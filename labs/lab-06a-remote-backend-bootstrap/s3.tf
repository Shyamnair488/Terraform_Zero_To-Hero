# Your remote-infra: the S3 bucket that will hold the state of OTHER projects.
resource "aws_s3_bucket" "Remote_S3" {
  bucket = var.bucket_name

  tags = {
    Name = var.bucket_name
  }
}

# Added: versioning (undo for state), encryption, no public access
resource "aws_s3_bucket_versioning" "Remote_S3" {
  bucket = aws_s3_bucket.Remote_S3.id
  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "Remote_S3" {
  bucket = aws_s3_bucket.Remote_S3.id
  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_public_access_block" "Remote_S3" {
  bucket                  = aws_s3_bucket.Remote_S3.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}
