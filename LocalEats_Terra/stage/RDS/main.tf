# ==========================================
# 1. 의존성 데이터 소스 (VPC Remote State)
# ==========================================
# 네트워크 계층(VPC)이 S3에 저장해둔 상태 파일(tfstate)을 읽어와서
# VPC ID 및 서브넷 그룹 등의 결과값(Outputs)을 동적으로 참조합니다.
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
# 2. 스테이징 Aurora 모듈 호출 및 구성
# ==========================================
module "main_aurora" {
  source = "../../modules/rds"

  # 환경 및 스펙 주입
  env            = var.env
  instance_class = var.db_instance_class

  # Django 앱 연동 정보
  db_name     = "djangodb"
  db_username = "postgres"
  db_password = var.db_password

  # 보안 그룹 주입 (콘솔 자원)
  db_sg_id = data.terraform_remote_state.security.outputs.rds_sg_id
  
  # 네트워크 자원 주입 (VPC Remote State에서 가져옴)
  vpc_id               = data.terraform_remote_state.vpc.outputs.vpc_id
  db_subnet_group_name = data.terraform_remote_state.vpc.outputs.database_subnet_group_name
}