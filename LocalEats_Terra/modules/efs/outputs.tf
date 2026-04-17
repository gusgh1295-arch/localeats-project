output "efs_id" {
  description = "생성된 EFS ID (Application 단계에서 사용)"
  value       = module.efs.id
}

output "efs_dns_name" {
  value = module.efs.dns_name
}