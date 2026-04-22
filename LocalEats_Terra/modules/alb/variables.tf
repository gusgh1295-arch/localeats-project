# ==========================================
# 공통 및 네트워크 설정
# ==========================================
variable "env" {
  description = "인프라 환경 구분 (예: stage, prod)"
  type        = string
}

variable "alb_name" {
  description = "로드밸런서의 이름"
  type        = string
}

variable "vpc_id" {
  description = "ALB가 생성될 VPC의 ID"
  type        = string
}

variable "public_subnets" {
  description = "ALB가 배치될 퍼블릭 서브넷 리스트 (외부 통신용)"
  type        = list(string)
}

# ==========================================
# 보안 자원 주입
# ==========================================
variable "console_alb_sg_id" {
  description = "콘솔에서 직접 생성한 ALB용 보안 그룹 ID (80/443 허용)"
  type        = string
}

