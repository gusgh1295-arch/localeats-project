# ==========================================
# 최종 배포 결과 출력
# ==========================================
# 이 값은 추후 EC2 계층에서 Django의 
# CACHES 설정(redis://...) 환경 변수로 전달됩니다.

output "stage_redis_endpoint" {
  description = "스테이징 Redis 접속 엔드포인트"
  value       = module.main_redis.redis_endpoint
}

