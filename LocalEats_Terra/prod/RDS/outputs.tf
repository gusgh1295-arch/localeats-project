# ==========================================
# 최종 배포 결과 출력 (Application 계층 연동용)
# ==========================================

output "db_writer_endpoint" {
  description = "Django DATABASES 'HOST' 설정용 (쓰기)"
  value       = module.mysql_rds.db_master_endpoint
}

output "db_reader_endpoint" {
  description = "Django 읽기 전용 DB 설정용 (읽기)"
  value       = module.mysql_rds.db_replica_endpoint
}
