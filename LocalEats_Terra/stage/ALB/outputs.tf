output "alb_dns_name" {
  description = "최종 접속 URL"
  value       = module.main_alb.alb_dns_name
}

output "http_listener_arn" {
  value = module.main_alb.http_listener_arn
}

