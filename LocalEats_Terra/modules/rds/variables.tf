# ==========================================
# 공통 및 인스턴스 설정
# ==========================================
variable "env" {
  description = "인프라 환경 구분 (예: stage, prod)"
  type        = string
}

variable "instance_class" {
  description = "Aurora 클러스터 내 개별 인스턴스의 스펙 (예: db.t3.medium, db.r6g.large)"
  type        = string
}

# ==========================================
# 데이터베이스 계정 및 설정
# ==========================================
variable "db_name" {
  description = "초기 생성될 데이터베이스 이름 (Django 앱과 연동할 기본 DB명)"
  type        = string
}

variable "db_username" {
  description = "데이터베이스 마스터 사용자 이름 (PostgreSQL의 경우 보통 'postgres' 사용)"
  type        = string
}

variable "db_password" {
  description = "데이터베이스 마스터 암호 (실무에서는 AWS Secrets Manager를 통한 자동 관리를 권장합니다)"
  type        = string
  sensitive   = true # 테라폼 로그나 화면에 암호가 노출되는 것을 방지
}

# ==========================================
# 네트워크 및 보안 자원 주입
# ==========================================
variable "console_sg_id" {
  description = "AWS 콘솔에서 수동으로 생성 및 관리하는 RDS 전용 보안 그룹 ID"
  type        = string
}

variable "db_subnet_group_name" {
  description = "VPC 계층에서 미리 생성하여 넘겨주는 데이터베이스 서브넷 그룹 이름"
  type        = string
}

variable "vpc_id" {
  description = "Aurora 클러스터가 배치될 VPC의 ID"
  type        = string
}