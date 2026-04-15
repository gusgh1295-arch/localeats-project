# =================================================================
# AWS 공식 RDS 모듈 사용 (MySQL 8.4.8)
# =================================================================
module "db" {
  source  = "terraform-aws-modules/rds/aws"
  version = "~> 6.0"

  identifier = "${var.env}-mysql-db"

  engine               = "mysql"
  engine_version       = "8.4.8"
  instance_class       = var.db_instance_class
  allocated_storage     = 20
  max_allocated_storage = 100 # 스토리지 오토 스케일링 활성화

  db_name  = var.db_name
  username = var.db_username
  password = var.db_password
  port     = "3306"

  # DB 서브넷 그룹 자동 생성
  create_db_subnet_group = true
  subnet_ids             = var.private_subnets
  vpc_security_group_ids = [var.rds_sg_id]

  # 파라미터 그룹 및 옵션 그룹 설정 (기본값 사용)
  family = "mysql8.4"
  major_engine_version = "8.4"

  # 백업 및 유지보수 설정 (모범 사례 적용)
  maintenance_window = "Mon:00:00-Mon:03:00"
  backup_window      = "03:00-06:00"
  enabled_cloudwatch_logs_exports = ["error", "general", "slowquery"]

  # 테스트 환경을 위한 설정 (삭제 시 스냅샷 미생성 및 삭제 보호 비활성화)
  skip_final_snapshot = true
  deletion_protection = false

  tags = {
    Environment = var.env
    Project     = "LocalEats"
    ManagedBy   = "Terraform"
  }
}