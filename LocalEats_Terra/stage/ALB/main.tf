# ==========================================
# 1. VPC Remote State 참조
# ==========================================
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
    bucket = "localeats-state-bucket-03301-2026-0413", 
    key    = "stage/security/terraform.tfstate", 
    region = "ap-northeast-2" 
  }
}

# ==========================================
# 2. ALB 모듈 호출
# ==========================================
module "main_alb" {
  source = "../../modules/alb"

  env      = var.env
  alb_name = "web-alb"

  # 콘솔 보안그룹 주입
  console_alb_sg_id = data.terraform_remote_state.security.outputs.alb_sg_id

  # VPC Remote State에서 출력값(Outputs) 가져오기
  vpc_id         = data.terraform_remote_state.vpc.outputs.vpc_id
  public_subnets = data.terraform_remote_state.vpc.outputs.public_subnets
}