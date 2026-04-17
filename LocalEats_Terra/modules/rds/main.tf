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

  # [중요] 레플리카 생성을 위해 백업 보존 기간이 0보다 커야 함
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

  # [핵심] 마스터 DB를 소스로 지정하여 복제본 생성
  replicate_source_db = module.db_master.db_instance_identifier
  
  # 레플리카는 마스터의 엔진/버전을 따르며 스토리지 설정도 동기화됨
  engine               = "mysql"
  engine_version       = "8.4.8"
  instance_class       = var.db_instance_class
  allocated_storage    = 20
  
  # 포트 및 보안 그룹 설정 (마스터와 동일하게 설정)
  port                   = "3306"
  vpc_security_group_ids = [var.rds_sg_id]

  # 레플리카는 백업 설정을 마스터와 다르게 가져갈 수 있음 (보통 0으로 설정 가능)
  backup_retention_period = 0
  skip_final_snapshot     = true
  deletion_protection     = false

  # 레플리카는 자체 username/password를 정의하지 않고 마스터를 계승함
  # 서브넷 그룹도 마스터에서 생성한 것을 재사용하거나 생략 가능
  create_db_subnet_group = false
  db_subnet_group_name   = module.db_master.db_instance_db_subnet_group_name

  tags = { Name = "${var.env}-mysql-replica" }
}