# ==========================================
# 오토스케일링 그룹 (ASG) 정보
# ==========================================
output "asg_name" {
  description = "생성된 오토스케일링 그룹의 이름"
  # main.tf의 resource "aws_autoscaling_group" "app_asg"와 이름을 맞춤
  value       = aws_autoscaling_group.app_asg.name
}

output "asg_arn" {
  description = "생성된 오토스케일링 그룹의 ARN"
  value       = aws_autoscaling_group.app_asg.arn
}

# ==========================================
# 시작 템플릿 (Launch Template) 정보
# ==========================================
output "launch_template_id" {
  description = "생성된 Launch Template의 ID"
  # main.tf의 resource "aws_launch_template" "app"과 이름을 맞춤
  value       = aws_launch_template.app.id
}

# ==========================================
# 보안 그룹 (Security Group) 정보
# ==========================================
output "app_sg_id" {
  description = "앱 서버에 적용된 보안 그룹 ID"
  value       = var.app_sg_id
}