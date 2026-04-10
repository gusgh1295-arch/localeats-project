# ==========================================
# 다른 리소스에서 참조할 결과값 출력
# ==========================================

output "alb_dns_name" {
  description = "생성된 로드밸런서의 DNS 주소 (브라우저 접속 주소)"
  value       = module.alb.dns_name
}

output "alb_arn" {
  description = "로드밸런서의 고유 식별자(ARN)"
  value       = module.alb.arn
}

output "http_listener_arn" {
  description = "80포트 리스너의 ARN (나중에 EC2 타겟 그룹을 연결할 때 사용)"
  value       = module.alb.listeners["http-80"].arn
}