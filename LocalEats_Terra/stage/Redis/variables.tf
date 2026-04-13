# ==========================================
# 스테이징(Stage) 환경 Redis 변수 설정
# ==========================================
variable "env" {
  type    = string
  default = "stage"
}

variable "redis_node_type" {
  description = "Redis 인스턴스 타입 (스테이징용 최소 사양)"
  type        = string
  default     = "cache.t3.micro" 
}

