data "aws_caller_identity" "current" {}

resource "aws_s3_bucket" "app" {
  # Account id keeps the GLOBAL bucket name unique for you (your original name could collide with someone else's)
  bucket = "${var.env}-${var.bucket_name}-${data.aws_caller_identity.current.account_id}"

  tags = {
    Name = "${var.env}-${var.bucket_name}"
    env  = var.env
  }
}
