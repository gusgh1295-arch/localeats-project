data "terraform_remote_state" "vpc" {
  backend = "s3"
  config = {
    bucket = "localeats-state-bucket-03301-2026-0413"
    key    = "stage/vpc/terraform.tfstate"
    region = "ap-northeast-2"
  }
}

# ==========================================
# 1. ALB 보안 그룹 (외부 접속 -> WAF 연동 예정)
# ==========================================
resource "aws_security_group" "alb" {
  name        = "stage-alb-sg"
  description = "Security group for ALB"
  vpc_id      = data.terraform_remote_state.vpc.outputs.vpc_id

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"] # 외부 전체 허용 (이후 WAF 연결)
  }

  ingress {
      description = "HTTPS from internet"
      from_port   = 443
      to_port     = 443
      protocol    = "tcp"
      cidr_blocks = ["0.0.0.0/0"]
    }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# ==========================================
# 2. Monitoring 보안 그룹 (Prometheus/Grafana)
# ==========================================
resource "aws_security_group" "monitoring" {
  name        = "stage-monitoring-sg"
  description = "Security group for Monitoring Server"
  vpc_id      = data.terraform_remote_state.vpc.outputs.vpc_id

  # 관리자용 VPN 또는 사내 IP에서 3000(Grafana) 접속 허용 (예시로 VPC 대역 전체 오픈)
  ingress {
    from_port   = 3000
    to_port     = 3000
    protocol    = "tcp"
    cidr_blocks = [data.terraform_remote_state.vpc.outputs.vpc_cidr_block] 
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# ==========================================
# 3. Application (Django) 보안 그룹
# ==========================================
resource "aws_security_group" "app" {
  name        = "stage-app-sg"
  description = "Security group for Django ASG"
  vpc_id      = data.terraform_remote_state.vpc.outputs.vpc_id

  ingress {
    from_port       = 80
    to_port         = 80
    protocol        = "tcp"
    security_groups = [aws_security_group.alb.id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# ==========================================
# 4. RDS (MySQL) 보안 그룹
# ==========================================
resource "aws_security_group" "rds" {
  name        = "stage-rds-sg"
  description = "Security group for MySQL 8.4" # 설명 수정
  vpc_id      = data.terraform_remote_state.vpc.outputs.vpc_id

  # [변경] PostgreSQL(5432) -> MySQL(3306)
  ingress {
    description     = "Allow MySQL traffic from App servers"
    from_port       = 3306 # MySQL 기본 포트
    to_port         = 3306
    protocol        = "tcp"
    # 보안 핵심: 아무나 들어오는 게 아니라, 오직 App 보안 그룹을 가진 녀석들만 허용
    security_groups = [aws_security_group.app.id] 
  }

  # 아웃바운드는 기본적으로 열어둡니다.
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# ==========================================
# 5. Redis 보안 그룹
# ==========================================
resource "aws_security_group" "redis" {
  name        = "stage-redis-sg"
  description = "Security group for Elasticache Redis"
  vpc_id      = data.terraform_remote_state.vpc.outputs.vpc_id

  ingress {
    from_port       = 6379
    to_port         = 6379
    protocol        = "tcp"
    security_groups = [aws_security_group.app.id] # 오직 App 서버만 Redis 접근 가능
  }
}

# ==========================================
# 6. EFS (Shared Storage) 보안 그룹
# ==========================================
resource "aws_security_group" "efs" {
  name        = "stage-efs-sg"
  description = "Security group for EFS Mount Targets"
  vpc_id      = data.terraform_remote_state.vpc.outputs.vpc_id

  ingress {
    description     = "Allow NFS traffic from Application SG"
    from_port       = 2049
    to_port         = 2049
    protocol        = "tcp"
    # 보안 핵심: 오직 App 보안 그룹을 가진 인스턴스만 데이터 접속 허용
    security_groups = [aws_security_group.app.id] 
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = { Name = "stage-efs-sg" }
}