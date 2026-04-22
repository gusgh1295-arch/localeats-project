output "app_secret_arn" {
  description = "앱 시크릿 ARN (Application 모듈에서 참조)"
  value       = aws_secretsmanager_secret.app.arn
}

output "app_secret_name" {
  description = "앱 시크릿 이름"
  value       = aws_secretsmanager_secret.app.name
}
