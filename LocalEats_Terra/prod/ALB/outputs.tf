output "alb_dns_name" {
  description = "최종 웹 접속 URL (브라우저 입력 주소)"
  value       = module.main_alb.alb_dns_name
}

output "http_listener_arn" {
  description = "80포트 리스너 ARN"
  value       = module.main_alb.http_listener_arn
}

# [추가] 이게 핵심입니다! 나중에 ASG에서 이 주소를 참조해서 EC2를 연결합니다.
output "target_group_arn" {
  description = "Application(ASG) 계층에서 참조할 대상 그룹 ARN"
  value       = module.main_alb.target_group_arn
}