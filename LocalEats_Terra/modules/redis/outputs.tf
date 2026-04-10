# ==========================================
# 애플리케이션 연동을 위한 접속 정보 출력
# ==========================================
output "redis_endpoint" {
  description = "Redis 클러스터의 Primary 접속 엔드포인트"
  value       = aws_elasticache_replication_group.this.primary_endpoint_address
}

output "redis_port" {
  description = "Redis 포트 번호 (기본값 6379)"
  value       = aws_elasticache_replication_group.this.port
}