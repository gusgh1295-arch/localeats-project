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

module "monitoring_system" {
  source = "../../modules/monitoring"

  env           = var.env
  instance_type = "t3.medium" # 프로메테우스/그라파나 구동을 위한 권장 사양
  console_sg_id = data.terraform_remote_state.security.outputs.monitoring_sg_id

  # VPC의 Private Subnet 중 첫 번째 대역에 배치
  subnet_id = data.terraform_remote_state.vpc.outputs.private_subnets[0]
}
