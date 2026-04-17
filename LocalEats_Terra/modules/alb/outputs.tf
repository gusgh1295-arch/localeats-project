# ==========================================
# 다른 리소스에서 참조할 결과값 출력
# ==========================================

output "alb_dns_name" {
  description = "생성된 로드밸런서의 DNS 주소"
  value       = module.alb.dns_name
}

output "alb_arn" {
  description = "로드밸런서의 고유 식별자(ARN)"
  value       = module.alb.arn
}

# [수정] 리스너 ARN 출력 방식 확인 (v9.0 기준)
output "http_listener_arn" {
  description = "80포트 리스너의 ARN"
  value       = module.alb.listeners["http-80"].arn
}

# [신규 추가!!] 이게 없으면 나중에 EC2 연결을 못 합니다.
output "target_group_arn" {
  description = "Application 계층(ASG)에서 참조할 대상 그룹 ARN"
  # 이전 main.tf에서 설정한 대상 그룹의 키값("ex-tg")을 사용합니다.
  value       = module.alb.target_groups["ex-tg"].arn
}