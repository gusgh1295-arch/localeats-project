# ==========================================
# 스테이징(Stage) 환경 데이터베이스 변수 설정
# ==========================================

variable "env" {
  type    = string
  default = "stage"
}

variable "db_password" {
  type      = string
  default   = "DjangoSecretPass123!"
  sensitive = true
}

variable "db_instance_class" {
  description = "MySQL 8.4 권장 사양 (범용 인스턴스 사용)"
  type        = string
  default     = "db.t3.medium" 
}