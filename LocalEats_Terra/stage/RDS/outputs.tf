# ==========================================
# 최종 배포 결과 출력
# ==========================================
# 이 값은 추후 EC2(Application) 계층에서 Django의 
# settings.py 환경 변수(DATABASES HOST)로 전달되어 사용됩니다.

output "stage_db_endpoint" {
  description = "스테이징 환경의 최종 데이터베이스 접속 엔드포인트"
  value       = module.main_aurora.cluster_endpoint
}

