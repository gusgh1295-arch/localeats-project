module "vpc" {
  source  = "terraform-aws-modules/vpc/aws"
  version = "5.5.0"

  name = var.vpc_name
  cidr = var.vpc_cidr
  azs  = var.azs

  # 서브넷 대역 할당
  public_subnets      = var.public_subnets
  private_subnets     = var.private_subnets
  database_subnets    = var.database_subnets
  elasticache_subnets = var.elasticache_subnets

  # IGW는 자동으로 생성됨 (MyVPC-igw)

  # NAT Gateway 설정 (Private Subnet 1, 2가 타고 나갈 NAT)
  enable_nat_gateway = true
  single_nat_gateway = true # NAT 1개만 생성 (EIP 자동 할당됨)

  # DB/Redis 라우팅 테이블 (아웃바운드 인터넷 격리)
  create_database_subnet_route_table    = true
  create_elasticache_subnet_route_table = true

  # 서브넷 그룹 자동 생성 (나중에 RDS, Redis 만들 때 매우 편함)
  create_database_subnet_group    = true
  create_elasticache_subnet_group = true

  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = {
    Environment = var.env
    Terraform   = "true"
  }
}

