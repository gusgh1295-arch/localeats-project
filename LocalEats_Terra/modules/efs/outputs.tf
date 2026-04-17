# modules/efs/outputs.tf

output "efs_id" {
  description = "EFS 파일 시스템 ID"
  value       = module.efs.id
}

output "efs_dns_name" {
  description = "EFS 접속용 DNS 주소"
  value       = module.efs.dns_name
}

# [문제의 원인!] 이 부분이 있어야 stage에서 efs_ap_id를 가져올 수 있습니다.
output "efs_ap_id" {
  description = "미디어 파일 전용 액세스 포인트 ID"
  # 외부 모듈(terraform-aws-modules)을 쓸 때 액세스 포인트 ID를 가져오는 경로입니다.
  value       = module.efs.access_points["media"].id
}