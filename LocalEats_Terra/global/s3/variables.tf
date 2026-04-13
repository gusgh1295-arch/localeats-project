variable "bucket_name" {
  description = "S3 버킷 이름"
  type        = string
  default     = "localeats-state-bucket-03301-2026"
}

variable "table_name" {
  description = "DynamoDB 테이블 이름"
  type        = string
  default     = "terraform-up-and-running-locks"
}

