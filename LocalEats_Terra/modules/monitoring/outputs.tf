output "monitoring_instance_id" {
  value = module.ec2_instance.id
}

output "monitoring_private_ip" {
  description = "모니터링 서버의 내부 IP (애플리케이션 에이전트들이 이 IP로 데이터를 쏩니다)"
  value       = module.ec2_instance.private_ip
}