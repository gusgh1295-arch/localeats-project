# VPC 정보 로드
data "terraform_remote_state" "vpc" {
  backend = "s3"
  config = {
    bucket = "localeats-state-bucket-03301-2026-0423"
    key    = "stage/vpc/terraform.tfstate"
    region = "ap-northeast-2"
  }
}

# 보안 그룹 정보 로드
data "terraform_remote_state" "security" {
  backend = "s3"
  config = { 
    bucket = "localeats-state-bucket-03301-2026-0423", 
    key    = "stage/security/terraform.tfstate", 
    region = "ap-northeast-2" 
  }
}

# [추가] App 서버의 Private IP를 가져오기 위한 Remote State
data "terraform_remote_state" "app_stack" {
  backend = "s3"
  config = {
    bucket = "localeats-state-bucket-03301-2026-0423"
    key    = "stage/application/terraform.tfstate" # 실제 app_stack이 저장된 경로
    region = "ap-northeast-2"
  }
}

module "monitoring_system" {
  source = "../../modules/monitoring"

  env           = var.env
  instance_type = "t3.medium"
  console_sg_id = data.terraform_remote_state.security.outputs.monitoring_sg_id
  subnet_id     = data.terraform_remote_state.vpc.outputs.private_subnets[0]

  # [추가] App 서버의 첫 번째 Private IP 전달
  app_private_ip = data.terraform_remote_state.app_stack.outputs.app_instance_private_ips[0]
}

