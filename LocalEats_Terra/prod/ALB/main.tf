# 1. VPC Remote State 참조 (서브넷, VPC ID용)
data "terraform_remote_state" "vpc" {
  backend = "s3"
  config = {
    bucket = "localeats-state-bucket-03301-2026-0423"
    key    = "stage/vpc/terraform.tfstate"
    region = "ap-northeast-2"
  }
}

# 2. Security Remote State 참조 (콘솔 SG용)
data "terraform_remote_state" "security" {
  backend = "s3"
  config = { 
    bucket = "localeats-state-bucket-03301-2026-0423"
    key    = "stage/security/terraform.tfstate"
    region = "ap-northeast-2" 
  }
}

# 3. ALB 모듈 호출
module "main_alb" {
  source = "../../modules/alb"

  env      = var.env
  alb_name = "web-alb"

  # 보안 그룹 ID 주입
  console_alb_sg_id = data.terraform_remote_state.security.outputs.alb_sg_id

  # 네트워크 정보 주입
  vpc_id         = data.terraform_remote_state.vpc.outputs.vpc_id
  public_subnets = data.terraform_remote_state.vpc.outputs.public_subnets
}