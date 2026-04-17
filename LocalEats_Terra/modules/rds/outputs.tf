output "db_master_address" {
  description = "마스터(쓰기) 데이터베이스 주소"
  value       = module.db_master.db_instance_address
}

output "db_master_endpoint" {
  description = "마스터(쓰기) 데이터베이스 엔드포인트"
  value       = module.db_master.db_instance_endpoint
}

output "db_replica_address" {
  description = "레플리카(읽기) 데이터베이스 주소"
  value       = module.db_replica.db_instance_address
}

output "db_replica_endpoint" {
  description = "레플리카(읽기) 데이터베이스 엔드포인트"
  value       = module.db_replica.db_instance_endpoint
}

output "db_instance_name" {
  description = "생성된 데이터베이스 이름"
  value       = module.db_master.db_instance_name
}