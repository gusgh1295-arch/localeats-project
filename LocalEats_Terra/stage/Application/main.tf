# =================================================================
# 1. 원격 상태(Remote State) 불러오기 (S3 Backend)
# =================================================================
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
    bucket = "localeats-state-bucket-03301-2026-0422"
    key    = "stage/security/terraform.tfstate"
    region = "ap-northeast-2"
  }
}

data "terraform_remote_state" "rds" {
  backend = "s3"
  config = {
    bucket = "localeats-state-bucket-03301-2026-0422"
    key    = "stage/rds/terraform.tfstate"
    region = "ap-northeast-2"
  }
}

data "terraform_remote_state" "redis" {
  backend = "s3"
  config = {
    bucket = "localeats-state-bucket-03301-2026-0422"
    key    = "stage/redis/terraform.tfstate"
    region = "ap-northeast-2"
  }
}

data "terraform_remote_state" "alb" {
  backend = "s3"
  config = {
    bucket = "localeats-state-bucket-03301-2026-0422"
    key    = "stage/alb/terraform.tfstate"
    region = "ap-northeast-2"
  }
}

data "terraform_remote_state" "monitoring" {
  backend = "s3"
  config = {
    bucket = "localeats-state-bucket-03301-2026-0422"
    key    = "stage/monitoring/terraform.tfstate"
    region = "ap-northeast-2"
  }
}

data "terraform_remote_state" "storage" {
  backend = "s3"
  config = {
    bucket = "localeats-state-bucket-03301-2026-0422"
    key    = "stage/efs/terraform.tfstate"
    region = "ap-northeast-2"
  }
}

data "terraform_remote_state" "secrets" {
  backend = "s3"
  config = {
    bucket = "localeats-state-bucket-03301-2026-0422"
    key    = "stage/secrets/terraform.tfstate"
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
  ami_id        = "ami-05e7eaf8ee25e42b5"
  instance_type = "t3.medium"

  # [2] 네트워크 및 보안
  vpc_id          = data.terraform_remote_state.vpc.outputs.vpc_id
  private_subnets = data.terraform_remote_state.vpc.outputs.private_subnets
  app_sg_id       = data.terraform_remote_state.security.outputs.app_sg_id

  # [3] 로드밸런서
  alb_listener_arn = data.terraform_remote_state.alb.outputs.http_listener_arn
  alb_dns          = data.terraform_remote_state.alb.outputs.alb_dns_name

  # [4] 비민감 DB 설정 (인프라 output에서 가져옴)
  db_host          = data.terraform_remote_state.rds.outputs.db_writer_endpoint
  db_readonly_host = data.terraform_remote_state.rds.outputs.db_reader_endpoint
  db_name          = "djangodb"
  db_user          = "postgres"
  db_readonly_user = "postgres"

  # [5] 앱 설정
  debug         = "False"
  allowed_hosts = data.terraform_remote_state.alb.outputs.alb_dns_name

  # [6] Secrets Manager ARN (민감값은 EC2 런타임에 직접 조회)
  db_secret_arn  = data.terraform_remote_state.rds.outputs.stage_db_secret_arn
  app_secret_arn = data.terraform_remote_state.secrets.outputs.app_secret_arn
}
