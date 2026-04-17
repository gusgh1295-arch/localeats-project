# ==========================================
# 1. 프로젝트 및 환경 식별자
# ==========================================
variable "env" {
  description = "배포 환경을 구분합니다 (예: stage, prod)"
  type        = string
}

# ==========================================
# 2. 데이터베이스 접속 및 생성 설정
# ==========================================
variable "db_name" {
  description = "생성할 논리적 데이터베이스의 이름 (Master에 적용되며 Replica로 동기화됨)"
  type        = string
}

variable "db_username" {
  description = "DB 마스터 사용자 이름"
  type        = string
}

variable "db_password" {
  description = "DB 마스터 비밀번호 (중요: 보안을 위해 Terraform 출력 시 마스킹 처리됨)"
  type        = string
  sensitive   = true # CLI나 로그에 비밀번호가 평문으로 노출되는 것을 방지합니다.
}

# ==========================================
# 3. 하드웨어 및 인스턴스 사양
# ==========================================
variable "db_instance_class" {
  description = "DB 인스턴스의 CPU/RAM 사양 (예: db.t3.micro, db.t3.medium)"
  type        = string
}

# ==========================================
# 4. 네트워크 및 보안 설정 (VPC 연동)
# ==========================================
variable "vpc_id" {
  description = "RDS가 배치될 VPC의 고유 ID"
  type        = string
}

variable "private_subnets" {
  description = "RDS 마운트 타겟이 생성될 프라이빗 서브넷 리스트 (최소 2개 이상의 AZ 필요)"
  type        = list(string)
}

variable "rds_sg_id" {
  description = "stage/Security 단계에서 생성한 RDS 전용 보안 그룹 ID"
  type        = string
}