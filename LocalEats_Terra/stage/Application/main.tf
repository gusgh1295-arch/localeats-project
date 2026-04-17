# =================================================================
# 1. 원격 상태(Remote State) 불러오기 (S3 Backend)
# =================================================================
data "terraform_remote_state" "vpc" {
  backend = "s3"
  config = {
    bucket = "localeats-state-bucket-03301-2026-0413"
    key    = "stage/vpc/terraform.tfstate"
    region = "ap-northeast-2"
  }
}

data "terraform_remote_state" "security" {
  backend = "s3"
  config = { 
    bucket = "localeats-state-bucket-03301-2026-0413"
    key    = "stage/security/terraform.tfstate"
    region = "ap-northeast-2" 
  }
}

data "terraform_remote_state" "rds" {
  backend = "s3"
  config = { 
    bucket = "localeats-state-bucket-03301-2026-0413"
    key    = "stage/rds/terraform.tfstate"
    region = "ap-northeast-2" 
  }
}

data "terraform_remote_state" "redis" {
  backend = "s3"
  config = { 
    bucket = "localeats-state-bucket-03301-2026-0413"
    key    = "stage/redis/terraform.tfstate"
    region = "ap-northeast-2" 
  }
}

data "terraform_remote_state" "alb" {
  backend = "s3"
  config = { 
    bucket = "localeats-state-bucket-03301-2026-0413"
    key    = "stage/alb/terraform.tfstate"
    region = "ap-northeast-2" 
  }
}

data "terraform_remote_state" "monitoring" {
  backend = "s3"
  config = { 
    bucket = "localeats-state-bucket-03301-2026-0413"
    key    = "stage/monitoring/terraform.tfstate"
    region = "ap-northeast-2" 
  }
}

data "terraform_remote_state" "storage" {
  backend = "s3"
  config = {
    bucket = "localeats-state-bucket-03301-2026-0413"
    key    = "stage/efs/terraform.tfstate" # EFS가 생성된 경로
    region = "ap-northeast-2"
  }
}

# =================================================================
# 2. Application 모듈 호출 (Django ASG, Target Group 등)
# =================================================================

module "app_stack" {
  source = "../../modules/app_stack"

  # [1] 기본 정보
  env           = "stage"
  ami_id        = "ami-0d6bb91b4396368d5"
  instance_type = "t3.medium"

  # [2] 네트워크 및 보안 (동적 참조)
  vpc_id           = data.terraform_remote_state.vpc.outputs.vpc_id
  private_subnets  = data.terraform_remote_state.vpc.outputs.private_subnets
  app_sg_id        = data.terraform_remote_state.security.outputs.app_sg_id
  
  # [3] 로드밸런서 (동적 참조)
  alb_listener_arn = data.terraform_remote_state.alb.outputs.http_listener_arn
  alb_dns_name     = data.terraform_remote_state.alb.outputs.alb_dns_name

  # [4] 데이터베이스 및 캐시 (동적 참조)
  db_host          = data.terraform_remote_state.rds.outputs.stage_db_endpoint
  db_readonly_host = data.terraform_remote_state.rds.outputs.stage_db_replica_endpoint
  redis_host       = data.terraform_remote_state.redis.outputs.stage_redis_endpoint
  
  # [5] EFS 및 모니터링 (동적 참조)
  efs_id           = data.terraform_remote_state.storage.outputs.efs_id
  monitoring_ip    = data.terraform_remote_state.monitoring.outputs.monitoring_private_ip

  # [6] 사용자가 직접 입력해야 하는 값들 (진짜 변수만!)
  db_name             = var.db_name
  db_user             = var.db_user
  db_password         = var.db_password
  naver_client_id     = var.naver_client_id
  naver_client_secret = var.naver_client_secret
  kakao_api_key       = var.kakao_api_key
}