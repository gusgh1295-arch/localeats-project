# ==========================================
# VPC 기본 정보 출력
# ==========================================

output "vpc_id" {
  description = "생성된 VPC의 ID (이후 생성될 보안 그룹, ALB 등이 이 VPC를 참조할 때 사용됩니다)"
  value       = module.vpc.vpc_id
}


# ==========================================
# 서브넷 ID 리스트 출력 (다른 리소스 배치용)
# ==========================================

output "public_subnets" {
  description = "퍼블릭 서브넷 ID 리스트 (주로 외부와 통신하는 ALB 배치를 위해 참조됩니다)"
  value       = module.vpc.public_subnets
}

output "private_subnets" {
  description = "프라이빗 서브넷 ID 리스트 (주로 Application을 구동하는 EC2 배치를 위해 참조됩니다)"
  value       = module.vpc.private_subnets
}

output "database_subnets" {
  description = "데이터베이스 서브넷 ID 리스트 (격리된 환경인 RDS 인스턴스 배치를 위해 참조됩니다)"
  value       = module.vpc.database_subnets
}

output "elasticache_subnets" {
  description = "캐시 서브넷 ID 리스트 (격리된 환경인 Redis/Elasticache 배치를 위해 참조됩니다)"
  value       = module.vpc.elasticache_subnets
}

# ==========================================
# 추가된 서브넷 그룹 이름 출력 (RDS / Redis 용)
# ==========================================

output "database_subnet_group_name" {
  description = "RDS(Aurora) 생성을 위한 데이터베이스 서브넷 그룹 이름"
  value       = module.vpc.database_subnet_group_name
}

output "elasticache_subnet_group_name" {
  description = "Redis 생성을 위한 캐시 서브넷 그룹 이름"
  value       = module.vpc.elasticache_subnet_group_name
}

output "vpc_cidr_block" {
  description = "VPC의 전체 CIDR 대역 (보안 그룹 연동용)"
  value       = module.vpc.vpc_cidr_block
}

