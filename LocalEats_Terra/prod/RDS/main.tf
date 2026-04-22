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

# =================================================================
# 2. 마스터/레플리카 통합 RDS 모듈 호출
# =================================================================
module "mysql_rds" {
  source = "../../modules/rds"

  env               = var.env
  db_name           = "localeats"
  db_username       = "admin"
  db_password       = var.db_password
  db_instance_class = var.db_instance_class

  vpc_id          = data.terraform_remote_state.vpc.outputs.vpc_id
  private_subnets = data.terraform_remote_state.vpc.outputs.private_subnets
  rds_sg_id       = data.terraform_remote_state.security.outputs.rds_sg_id
}