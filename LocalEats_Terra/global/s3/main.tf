# 1. S3 버킷 생성 (tfstate 저장용)
resource "aws_s3_bucket" "terraform_state" {
  bucket = "localeats-state-bucket-03301-2026-0423"

  force_destroy = true
  # 실수로 버킷을 삭제하는 것을 방지
  lifecycle {
    prevent_destroy = false
    # 삭제하고 싶으면 이 부분을 false로 바꾸고 Apply후
    # Destroy를 해야 삭제가 됩니다.
    # 그 후 다시 true로 바꿔주는 것을 권장드립니다.
  }
}

# 2. 버킷 버전 관리 (파일 변경 이력 관리)
resource "aws_s3_bucket_versioning" "enabled" {
  bucket = aws_s3_bucket.terraform_state.id
  versioning_configuration {
    status = "Enabled"
  }
}

# 3. DynamoDB 테이블 생성 (State Locking 용도)
resource "aws_dynamodb_table" "terraform_locks" {
  name         = "terraform-up-and-running-locks"
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "LockID"

  attribute {
    name = "LockID"
    type = "S"
  }
}