# stage/VPC/outputs.tf

output "stage_vpc_id" {
  description = "생성된 VPC의 ID"
  value       = module.main_vpc.vpc_id
}

output "stage_public_subnets" {
  description = "생성된 퍼블릭 서브넷 리스트"
  value       = module.main_vpc.public_subnets # (또는 public_subnet_ids 등 modules/vpc에서 정의한 출력값 이름)
}

# (만약 NAT IP도 출력하고 계셨다면 아래처럼 수정)
# output "stage_nat_public_ip" {
#   value = module.main_vpc.nat_gateway_ip 
# }

# ==================================================
# ★ 중요: 다음 단계(RDS 등)에서 이 값들을 그대로 써야 하므로 
# 아래 출력값들도 꼭 포함해 주세요!
# ==================================================
output "vpc_id" {
  value = module.main_vpc.vpc_id
}

output "public_subnets" {
  value = module.main_vpc.public_subnets
}

output "private_subnets" {
  value = module.main_vpc.private_subnets
}

output "database_subnet_group_name" {
  value = module.main_vpc.database_subnet_group_name
}

output "elasticache_subnet_group_name" {
  value = module.main_vpc.elasticache_subnet_group_name
}

output "vpc_cidr_block" {
  description = "VPC의 전체 CIDR 대역"
  value       = module.main_vpc.vpc_cidr_block
}


