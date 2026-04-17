# ==========================================
# 1. AWS 리전 설정
# ==========================================
variable "aws_region" {
  description = "인프라가 배포될 AWS 리전"
  type        = string
  default     = "ap-northeast-2"
}

# ==========================================
# 2. 프로젝트 공통 식별자
# ==========================================
variable "env" {
  description = "배포 환경 (stage/prod)"
  type        = string
  default     = "stage"
}

variable "name" {
  description = "프로젝트 명칭 (LocalEats)"
  type        = string
  default     = "localeats"
}

# [참고] vpc_id, subnet_ids, efs_sg_id 등은 
# main.tf의 terraform_remote_state에서 가져오므로 
# 별도의 변수 선언이 필요 없습니다.