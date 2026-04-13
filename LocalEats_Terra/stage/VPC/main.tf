# ==========================================
# 메인 VPC 모듈 호출 (Network Foundation)
# ==========================================
# ../../modules/vpc 경로에 작성해둔 Wrapper 모듈을 불러와 
# stage 환경(variables.tf)에 선언된 실제 CIDR 값들을 주입합니다.

module "main_vpc" {
  source = "../../modules/vpc"

  # 1. 공통 속성 주입
  env      = var.env      # 환경 구분 (예: stage)
  vpc_name = var.vpc_name # VPC 이름 (예: MyVPC)
  vpc_cidr = var.vpc_cidr # VPC 전체 네트워크 대역
  azs      = var.azs      # 리소스가 분산될 가용 영역 리스트

  # 2. 서브넷 대역 주입 (3-Tier + Cache 아키텍처 구성)
  public_subnets      = var.public_subnets      # 외부 통신용 (IGW 연결, ALB/NAT 배치)
  private_subnets     = var.private_subnets     # 내부 애플리케이션용 (NAT 연결, EC2 배치)
  database_subnets    = var.database_subnets    # 데이터베이스용 (외부 격리, RDS 배치)
  elasticache_subnets = var.elasticache_subnets # 캐시 메모리용 (외부 격리, Redis 배치)
}

