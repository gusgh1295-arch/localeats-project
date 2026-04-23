variable "env" {
  description = "배포 환경을 구분합니다 (예: stage, prod)"
  type        = string
}

variable "db_name" {
  description = "데이터베이스 이름"
  type        = string
  default     = "localeats"
}

variable "db_username" {
  description = "마스터 DB 사용자 이름"
  type        = string
  default     = "admin"
}

variable "db_password" {
  description = "마스터 DB 비밀번호 (Secrets Manager의 app 시크릿에도 동일값 저장 필요)"
  type        = string
  sensitive   = true
  default     = "LocaleatsDB_Pass2024!"
}

variable "db_instance_class" {
  description = "RDS 인스턴스 클래스"
  type        = string
  default     = "db.t3.medium"
}

variable "private_subnets" {
  description = "RDS가 배치될 프라이빗 서브넷 ID 목록"
  type        = list(string)
}

variable "vpc_id" {
  description = "VPC ID"
  type        = string
  default     = ""
}

variable "rds_sg_id" {
  description = "RDS에 적용할 보안 그룹 ID"
  type        = string
}
