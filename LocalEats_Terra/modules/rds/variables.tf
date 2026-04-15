variable "env" {
  description = "배포 환경 (예: stage, prod)"
  type        = string
}

variable "db_name" {
  description = "생성할 데이터베이스 이름"
  type        = string
}

variable "db_username" {
  description = "데이터베이스 마스터 사용자명"
  type        = string
}

variable "db_password" {
  description = "데이터베이스 마스터 비밀번호"
  type        = string
  sensitive   = true
}

variable "db_instance_class" {
  description = "DB 인스턴스 타입 (예: db.t3.micro)"
  type        = string
}

variable "vpc_id" {
  description = "RDS가 위치할 VPC ID"
  type        = string
}

variable "private_subnets" {
  description = "RDS가 위치할 프라이빗 서브넷 리스트"
  type        = list(string)
}

variable "rds_sg_id" {
  description = "RDS용 보안 그룹 ID"
  type        = string
}