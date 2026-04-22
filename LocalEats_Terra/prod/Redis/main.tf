# ==========================================
# 1. 의존성 데이터 소스 (VPC Remote State)
# ==========================================
# S3에 저장된 VPC 상태 파일을 읽어와서 Elasticache 전용 격리 서브넷을 찾습니다.
data "terraform_remote_state" "vpc" {
  backend = "s3"
  config = {
    bucket = "localeats-state-bucket-03301-2026-0422"
    key    = "stage/vpc/terraform.tfstate"
    region = "ap-northeast-2"
  }
}
data "terraform_remote_state" "security" {
  backend = "s3"
  config = { 
    bucket = "localeats-state-bucket-03301-2026-0422", 
    key    = "stage/security/terraform.tfstate", 
    region = "ap-northeast-2" 
  }
}

# ==========================================
# 2. Redis 캐시 계층 생성
# ==========================================
module "main_redis" {
  source = "../../modules/redis"

  env        = var.env
  cluster_id = "django-cache" # 직관적인 클러스터 이름 지정
  node_type  = var.redis_node_type

  security_group_ids = data.terraform_remote_state.security.outputs.redis_sg_id

  # VPC 출력값에서 Elasticache 서브넷 그룹 이름 주입
  # (이름이 길 수 있으니 오타에 주의하세요)
  elasticache_subnet_group_name = data.terraform_remote_state.vpc.outputs.elasticache_subnet_group_name
}