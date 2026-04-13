output "monitoring_instance_id" {
  description = "생성된 모니터링 서버의 인스턴스 ID"
  value       = module.monitoring_system.monitoring_instance_id
}

output "monitoring_private_ip" {
  description = "모니터링 서버의 프라이빗 IP (Application 계층에서 참조)"
  value       = module.monitoring_system.monitoring_private_ip
}

