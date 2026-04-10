# ==========================================
# 스테이징(Stage) 환경 데이터베이스 변수 설정
# ==========================================

variable "env" {
  description = "현재 배포 환경"
  type        = string
  default     = "stage"
}

variable "console_rds_sg_id" {
  description = "스테이징 DB에 적용할 콘솔 생성 보안 그룹 ID (반드시 수정 필요!)"
  type        = string
  default     = "sg-0xxxxxxxxxxxxxxx" 
}

variable "db_password" {
  description = "데이터베이스 접속 패스워드 (로컬 테스트용 기본값, 운영 시 환경변수 주입)"
  type        = string
  default     = "DjangoSecretPass123!"
  sensitive   = true
}

variable "db_instance_class" {
  description = "스테이징 환경 Aurora 인스턴스 사양 (PostgreSQL은 t3.medium 이상 요구됨)"
  type        = string
  default     = "db.t3.medium" 
}