# ==========================================
# 최종 배포 결과 출력
# ==========================================
# 이 값은 추후 EC2(Application) 계층에서 Django의 
# settings.py 환경 변수(DATABASES HOST)로 전달되어 사용됩니다.

output "stage_db_endpoint" {
  value = module.mysql_rds.db_instance_endpoint
}

