# ==========================================
# Amazon Aurora PostgreSQL 클러스터 생성
# ==========================================
module "aurora" {
  source  = "terraform-aws-modules/rds-aurora/aws"
  version = "~> 9.0" # 파괴적 변경 방지를 위한 메이저 버전 고정

  name = "${var.env}-${var.db_name}-cluster"

  # [엔진 설정] Django ORM의 성능을 극대화하기 위한 PostgreSQL 선택
  engine         = "aurora-postgresql"
  engine_version = "15.4" # 안정성이 검증된 버전 지정
  port           = 5432

  # [컴퓨팅 설정] Aurora는 스토리지와 컴퓨팅이 분리되어 있어, 인스턴스만 따로 정의합니다.
  instances = {
    1 = {
      instance_class = var.instance_class
    }
  }

  # [네트워크 연동] Remote State로 전달받은 VPC 및 서브넷 정보 주입
  vpc_id               = var.vpc_id
  db_subnet_group_name = var.db_subnet_group_name
  
  # [보안 연동] 테라폼 내부에서 SG 생성을 끄고, 콘솔에서 만든 SG ID를 직접 매핑
  create_security_group  = false
  vpc_security_group_ids = [var.console_sg_id]

  # [인증 정보]
  database_name   = var.db_name
  master_username = var.db_username
  master_password = var.db_password
  manage_master_user_password = false # 암호 자동 로테이션 비활성화 (수동 관리)

  # [환경 최적화] Stage/Dev 환경을 위한 비용 및 운영 최적화 설정
  apply_immediately   = true  # 변경 사항 발생 시 즉시 적용 (운영 환경은 false 권장)
  skip_final_snapshot = true  # 클러스터 삭제 시 마지막 백업을 남기지 않음 (비용 절감)
  deletion_protection = false # 실수로 인한 삭제 방지 기능 비활성화

  tags = {
    Environment = var.env
    ManagedBy   = "Terraform"
  }
}