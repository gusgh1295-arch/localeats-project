# ==========================================
# 1. 기본 인프라 설정 (Infrastructure)
# ==========================================
variable "env" {
  description = "배포 환경 (예: stage, prod)"
  type        = string
}

variable "vpc_id" {
  description = "애플리케이션이 배포될 VPC ID"
  type        = string
}

variable "private_subnets" {
  description = "ASG 인스턴스가 배치될 프라이빗 서브넷 리스트"
  type        = list(string)
}

variable "ami_id" {
  description = "사용할 골든 AMI ID"
  type        = string
}

variable "instance_type" {
  description = "EC2 인스턴스 타입"
  type        = string
  default     = "t3.medium"
}

variable "app_sg_id" {
  description = "App 인스턴스용 보안 그룹 ID"
  type        = string
}

variable "alb_listener_arn" {
  description = "라우팅 규칙을 추가할 ALB 리스너 ARN"
  type        = string
}

variable "alb_dns_name" {
  description = "Django ALLOWED_HOSTS 및 CSRF 설정에 사용될 ALB DNS 주소"
  type        = string
}

# ==========================================
# 2. 데이터베이스 및 스토리지 (DB & Storage)
# ==========================================
variable "db_name" {
  description = "MySQL 데이터베이스 이름"
  type        = string
  default     = "localeats"
}

variable "db_user" {
  description = "데이터베이스 접속 계정"
  type        = string
}

variable "db_password" {
  description = "데이터베이스 접속 비밀번호"
  type        = string
  sensitive   = true
}

variable "db_host" {
  description = "RDS 마스터(Write) 엔드포인트"
  type        = string
}

variable "db_readonly_host" {
  description = "RDS 복제본(Read) 엔드포인트"
  type        = string
}

variable "redis_host" {
  description = "ElastiCache Redis 엔드포인트"
  type        = string
  default     = "localhost"
}

variable "efs_id" {
  description = "미디어 파일 공유를 위한 EFS ID"
  type        = string
}

# ==========================================
# 3. 외부 API 및 모니터링 (API & Monitoring)
# ==========================================
variable "monitoring_ip" {
  description = "프로메테우스/그라파나 모니터링 서버 IP"
  type        = string
}

variable "naver_client_id" {
  description = "네이버 지도 API 클라이언트 ID"
  type        = string
}

variable "naver_client_secret" {
  description = "네이버 지도 API 클라이언트 시크릿"
  type        = string
  sensitive   = true
}

variable "kakao_api_key" {
  description = "카카오 REST API 키"
  type        = string
  sensitive   = true
}