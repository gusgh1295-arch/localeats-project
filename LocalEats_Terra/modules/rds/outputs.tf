output "db_instance_address" {
  description = "데이터베이스 인스턴스 주소"
  value       = module.db.db_instance_address
}

output "db_instance_endpoint" {
  description = "데이터베이스 연결 엔드포인트"
  value       = module.db.db_instance_endpoint
}

output "db_instance_name" {
  description = "생성된 데이터베이스 이름"
  value       = module.db.db_instance_name
}