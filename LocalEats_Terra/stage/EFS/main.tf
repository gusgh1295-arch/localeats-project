# 1. VPC 정보 참조 (Subnet ID 필요)
data "terraform_remote_state" "vpc" {
  backend = "s3"
  config = {
    bucket = "localeats-state-bucket-03301-2026-0413"
    key    = "stage/vpc/terraform.tfstate"
    region = "ap-northeast-2"
  }
}

# 2. Security 정보 참조 (EFS SG ID 필요)
data "terraform_remote_state" "sg" {
  backend = "s3"
  config = {
    bucket = "localeats-state-bucket-03301-2026-0413"
    key    = "stage/security/terraform.tfstate"
    region = "ap-northeast-2"
  }
}

# 3. EFS 배포
module "efs" {
  source     = "../../modules/efs"
  env        = "stage"
  name       = "localeats"
  vpc_id     = data.terraform_remote_state.vpc.outputs.vpc_id
  subnet_ids = data.terraform_remote_state.vpc.outputs.private_subnets
  efs_sg_id  = data.terraform_remote_state.sg.outputs.efs_sg_id
}