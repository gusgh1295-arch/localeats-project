# 편의성을 위해 ALB의 상태 파일에서 접속 주소를 한 번 더 끌어와 출력해줍니다.
output "service_url" {
  description = "웹 브라우저에서 접속할 최종 서비스 URL"
  value       = "http://${data.terraform_remote_state.alb.outputs.alb_dns_name}"
}

output "asg_name" {
  description = "생성된 Auto Scaling Group의 이름"
  value       = module.main_app.asg_name 
  # (주의: app_stack 모듈의 outputs.tf에 asg_name 출력이 정의되어 있어야 합니다)
}

