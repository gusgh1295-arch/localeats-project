# ==========================================
# 1. Django 관련 출력
# ==========================================
output "django_secret_key" {
  description = "테라폼 random_password로 자동 생성된 Django SECRET_KEY"
  value       = random_password.django_secret.result
  sensitive   = true # terraform apply 시 화면에 노출되지 않도록 설정
}

# ==========================================
# 2. 로드 밸런싱 관련 출력 (ALB/TG)
# ==========================================
output "target_group_arn" {
  description = "App 인스턴스들이 속한 대상 그룹(Target Group)의 ARN"
  value       = aws_lb_target_group.app_tg.arn
}

# ==========================================
# 3. 오토 스케일링 관련 출력 (ASG)
# ==========================================
output "asg_name" {
  description = "생성된 오토 스케일링 그룹의 이름"
  value       = aws_autoscaling_group.app_asg.name
}

output "asg_id" {
  description = "생성된 오토 스케일링 그룹의 ID"
  value       = aws_autoscaling_group.app_asg.id
}
# ==========================================
# 4. 모니터링을 위한 인스턴스 IP 출력 
# ==========================================

# 현재 오토 스케일링 그룹(ASG)에서 실행 중인 인스턴스 정보를 가져오는 데이터 소스
data "aws_instances" "app_instances" {
  instance_tags = {
    "aws:autoscaling:groupName" = aws_autoscaling_group.app_asg.name
  }

  instance_state_names = ["running"]
}

output "app_instance_private_ips" {
  description = "App ASG 내에서 현재 실행 중인 인스턴스들의 Private IP 리스트"
  value       = data.aws_instances.app_instances.private_ips
}