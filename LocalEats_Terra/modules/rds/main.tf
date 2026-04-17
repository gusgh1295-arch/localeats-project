# =================================================================
# 1. Master DB 생성 (쓰기 전용 - Primary)
# =================================================================
module "db_master" {
  source  = "terraform-aws-modules/rds/aws"
  version = "~> 6.0"

  identifier = "${var.env}-mysql-master"

  engine               = "mysql"
  engine_version       = "8.4.8"
  instance_class       = var.db_instance_class
  allocated_storage    = 20
  max_allocated_storage = 100

  db_name  = var.db_name
  username = var.db_username
  password = var.db_password
  port     = "3306"

  # [에러 해결 1] 복제본 생성을 방해하는 비밀번호 관리 기능 비활성화
  manage_master_user_password = false

  # 레플리카 복제를 위해 백업 보존 기간 필수
  backup_retention_period = 7
  maintenance_window      = "Mon:00:00-Mon:03:00"
  backup_window           = "03:00-06:00"

  create_db_subnet_group = true
  subnet_ids             = var.private_subnets
  vpc_security_group_ids = [var.rds_sg_id]

  family               = "mysql8.4"
  major_engine_version = "8.4"

  skip_final_snapshot = true
  deletion_protection = false

  tags = { Name = "${var.env}-mysql-master" }
}

# =================================================================
# 2. Replica DB 생성 (읽기 전용 - Read Replica)
# =================================================================
module "db_replica" {
  source  = "terraform-aws-modules/rds/aws"
  version = "~> 6.0"

  identifier = "${var.env}-mysql-replica"

  # 마스터의 ARN을 참조하여 복제 대상 지정
  replicate_source_db = module.db_master.db_instance_arn
  
  engine               = "mysql"
  engine_version       = "8.4.8"
  instance_class       = var.db_instance_class
  
  # [워닝 해결] 레플리카는 마스터의 용량을 상속받으므로 allocated_storage 제거
  
  port                   = "3306"
  vpc_security_group_ids = [var.rds_sg_id]

  family               = "mysql8.4"
  major_engine_version = "8.4"

  backup_retention_period = 0
  skip_final_snapshot     = true
  deletion_protection     = false

  create_db_subnet_group = false
  db_subnet_group_name   = module.db_master.db_subnet_group_id

  tags = { Name = "${var.env}-mysql-replica" }
}