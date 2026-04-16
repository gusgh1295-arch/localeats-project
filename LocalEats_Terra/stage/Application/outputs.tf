# =================================================================
# Application 계층 출력값 (Outputs)
# =================================================================

output "service_url" {
  description = "사용자가 접속할 수 있는 ALB의 DNS 주소"
  value       = "http://${data.terraform_remote_state.alb.outputs.alb_dns_name}"
}

output "asg_name" {
  description = "생성된 오토 스케일링 그룹 이름"
  value       = module.app_stack.asg_name 
}