# ==========================================
# 1. 이전 단계의 모든 Remote State 불러오기
# ==========================================
data "terraform_remote_state" "security" {
  backend = "s3"
  config = { 
    bucket = "localeats-state-bucket-03301-2026-0413", 
    key    = "stage/security/terraform.tfstate", 
    region = "ap-northeast-2" 
  }
}
data "terraform_remote_state" "vpc" {
  backend = "s3"
  config = { bucket = "localeats-state-bucket-03301-2026-0413", 
  key = "stage/vpc/terraform.tfstate", 
  region = "ap-northeast-2" }
}
data "terraform_remote_state" "rds" {
  backend = "s3"
  config = { bucket = "localeats-state-bucket-03301-2026-0413", 
  key = "stage/rds/terraform.tfstate", 
  region = "ap-northeast-2" }
}
data "terraform_remote_state" "redis" {
  backend = "s3"
  config = { bucket = "localeats-state-bucket-03301-2026-0413", 
  key = "stage/redis/terraform.tfstate", 
  region = "ap-northeast-2" }
}
data "terraform_remote_state" "alb" {
  backend = "s3"
  config = { bucket = "localeats-state-bucket-03301-2026-0413", 
  key = "stage/alb/terraform.tfstate", 
  region = "ap-northeast-2" }
}
data "terraform_remote_state" "monitoring" {
  backend = "s3"
  config = { bucket = "localeats-state-bucket-03301-2026-0413", 
  key = "stage/monitoring/terraform.tfstate", 
  region = "ap-northeast-2" }
}

# ==========================================
# 2. Application 모듈 호출 및 융합
# ==========================================
module "main_app" {
  source = "../../modules/app_stack"

  env           = var.env
  ami_id        = var.ami_id
  instance_type = "t3.small" # 스테이징 환경에서는 t3.small로 충분히 테스트 가능
  app_sg_id = data.terraform_remote_state.security.outputs.app_sg_id

  # VPC 정보 주입 (Private Subnet에 배치)
  vpc_id          = data.terraform_remote_state.vpc.outputs.vpc_id
  private_subnets = data.terraform_remote_state.vpc.outputs.private_subnets

  # ALB 리스너 연동 (트래픽 받기)
  alb_listener_arn = data.terraform_remote_state.alb.outputs.http_listener_arn

  # Userdata 스크립트에 주입할 환경 변수 세팅 (DB, Cache, Monitoring)
  db_host       = data.terraform_remote_state.rds.outputs.stage_db_endpoint
  redis_host    = data.terraform_remote_state.redis.outputs.stage_redis_endpoint
  monitoring_ip = data.terraform_remote_state.monitoring.outputs.monitoring_private_ip
}