# =================================================================
# 1. 원격 상태(Remote State) 불러오기 (S3 Backend)
# =================================================================

# VPC 계층의 상태 정보 가져오기
data "terraform_remote_state" "vpc" {
  backend = "s3"
  config = {
    bucket = "localeats-state-bucket-03301-2026-0413"
    key    = "stage/vpc/terraform.tfstate"
    region = "ap-northeast-2"
  }
}

# Security 계층의 상태 정보 가져오기
data "terraform_remote_state" "security" {
  backend = "s3"
  config = { 
    bucket = "localeats-state-bucket-03301-2026-0413"
    key    = "stage/security/terraform.tfstate"
    region = "ap-northeast-2" 
  }
}

# =================================================================
# 2. 공식 RDS 모듈 호출 (MySQL 8.0)
# =================================================================
module "mysql_rds" {
  source = "../../modules/rds" # 선우님의 모듈 경로에 맞게 확인해주세요

  env               = "stage"
  db_name           = "localeats"
  db_username       = "admin"
  db_password       = "YourStrongPassword123!" # 보안상 실제 환경에서는 별도 관리 권장
  db_instance_class = "db.t3.micro"

  # S3에서 불러온 원격 상태(Remote State) 데이터를 주입합니다.
  vpc_id          = data.terraform_remote_state.vpc.outputs.vpc_id
  private_subnets = data.terraform_remote_state.vpc.outputs.private_subnets
  rds_sg_id       = data.terraform_remote_state.security.outputs.rds_sg_id
}

# =================================================================
# 3. 출력값 (Outputs)
# =================================================================
# 이 값을 나중에 Application 계층의 userdata나 테라폼 변수로 넘겨줍니다.
output "db_host" {
  description = "Application 계층에서 참조할 RDS 인스턴스 주소"
  value       = module.mysql_rds.db_instance_address
}