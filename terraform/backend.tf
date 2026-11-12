# S3 Bucket to hold the state file
resource "aws_s3_bucket" "tf_state" {
  bucket        = "trello-tf-state"
  force_destroy = false
}

resource "aws_s3_bucket_versioning" "state_versioning" {
  bucket = aws_s3_bucket.tf_state.id
  versioning_configuration {
    status = "Enabled"
  }
}
