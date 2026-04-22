# ==========================================
# 1. EFS 식별 정보 출력
# ==========================================
output "efs_id" {
  description = "생성된 EFS 파일 시스템의 ID (Application 마운트용)"
  value       = module.efs.efs_id
}

# ==========================================
# 2. EFS 연결 정보 출력
# ==========================================
output "efs_dns_name" {
  description = "EFS 접속을 위한 DNS 주소"
  value       = module.efs.efs_dns_name
}

# ==========================================
# 3. 액세스 포인트 정보 출력
# ==========================================
output "efs_ap_id" {
  description = "미디어 파일 전용 액세스 포인트 ID"
  value       = module.efs.efs_ap_id
}