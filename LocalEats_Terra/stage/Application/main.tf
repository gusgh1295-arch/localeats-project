# =================================================================
# 1. 원격 상태(Remote State) 불러오기 (S3 Backend)
# =================================================================

data "terraform_remote_state" "vpc" {
  backend = "s3"
  config = {
    bucket = "localeats-state-bucket-03301-2026-0413"
    key    = "stage/vpc/terraform.tfstate"       # <-- 소문자 vpc
    region = "ap-northeast-2"
  }
}

data "terraform_remote_state" "security" {
  backend = "s3"
  config = { 
    bucket = "localeats-state-bucket-03301-2026-0413"
    key    = "stage/security/terraform.tfstate"  # <-- 소문자 security
    region = "ap-northeast-2" 
  }
}

data "terraform_remote_state" "rds" {
  backend = "s3"
  config = { 
    bucket = "localeats-state-bucket-03301-2026-0413"
    key    = "stage/rds/terraform.tfstate"       # <-- 소문자 rds
    region = "ap-northeast-2" 
  }
}

data "terraform_remote_state" "redis" {
  backend = "s3"
  config = { 
    bucket = "localeats-state-bucket-03301-2026-0413"
    key    = "stage/redis/terraform.tfstate"     # <-- 소문자 redis
    region = "ap-northeast-2" 
  }
}

data "terraform_remote_state" "alb" {
  backend = "s3"
  config = { 
    bucket = "localeats-state-bucket-03301-2026-0413"
    key    = "stage/alb/terraform.tfstate"       # <-- 소문자 alb
    region = "ap-northeast-2" 
  }
}

data "terraform_remote_state" "monitoring" {
  backend = "s3"
  config = { 
    bucket = "localeats-state-bucket-03301-2026-0413"
    key    = "stage/monitoring/terraform.tfstate" # <-- 소문자 monitoring
    region = "ap-northeast-2" 
  }
}

# =================================================================
# 2. Application 모듈 호출 (Django ASG, Target Group 등)
# =================================================================

module "app_stack" {
  source = "../../modules/app_stack"

  # [1] 기본 정보 및 골든 AMI
  env           = "stage"
  ami_id        = "ami-097ae6d3b77df772b"
  instance_type = "t3.medium"

  # [2] 네트워크 및 보안 참조
  vpc_id          = data.terraform_remote_state.vpc.outputs.vpc_id
  private_subnets = data.terraform_remote_state.vpc.outputs.private_subnets
  app_sg_id       = data.terraform_remote_state.security.outputs.app_sg_id
  
  # [3] 로드밸런서 참조 
  alb_listener_arn = data.terraform_remote_state.alb.outputs.http_listener_arn
  
  # [4] 데이터베이스, 캐시, 모니터링 주소 참조 
  db_host       = data.terraform_remote_state.rds.outputs.stage_db_endpoint
  redis_host    = data.terraform_remote_state.redis.outputs.stage_redis_endpoint
  monitoring_ip = data.terraform_remote_state.monitoring.outputs.monitoring_private_ip
}