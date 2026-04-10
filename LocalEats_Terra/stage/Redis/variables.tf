# ==========================================
# 스테이징(Stage) 환경 Redis 변수 설정
# ==========================================
variable "env" {
  type    = string
  default = "stage"
}

variable "console_redis_sg_id" {
  description = "콘솔에서 생성한 Redis 전용 보안그룹 ID"
  type        = string
  default     = "sg-0xxxxxxxxxxxxxxx" # 실제 콘솔 ID로 변경하세요!
}

variable "redis_node_type" {
  description = "Redis 인스턴스 타입 (스테이징용 최소 사양)"
  type        = string
  default     = "cache.t3.micro" 
}