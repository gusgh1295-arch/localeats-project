# ==========================================
# 공통 및 인스턴스 설정
# ==========================================
variable "env" {
  description = "인프라 환경 구분 (예: stage, prod)"
  type        = string
}

variable "cluster_id" {
  description = "Redis 클러스터 식별자 이름 (예: django-cache)"
  type        = string
}

variable "node_type" {
  description = "캐시 노드 인스턴스 사양 (예: cache.t3.micro)"
  type        = string
}

# ==========================================
# 네트워크 및 보안 설정
# ==========================================
variable "console_sg_id" {
  description = "콘솔에서 직접 생성한 Redis용 보안 그룹 ID"
  type        = string
}

variable "elasticache_subnet_group_name" {
  description = "VPC 모듈에서 생성된 Elasticache 전용 서브넷 그룹 이름"
  type        = string
}