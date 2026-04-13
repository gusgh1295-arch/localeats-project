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

  # [규칙 1] ALB에서 들어오는 웹 트래픽만 허용
  ingress {
    from_port       = 80 # Nginx 수신 포트
    to_port         = 80
    protocol        = "tcp"
    security_groups = [aws_security_group.alb.id]
  }

  # [규칙 2] 모니터링 서버가 Node Exporter(9100) 메트릭을 수집할 수 있도록 허용
  ingress {
    from_port       = 9100
    to_port         = 9100
    protocol        = "tcp"
    security_groups = [aws_security_group.monitoring.id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# ==========================================
# 4. RDS (Aurora) 보안 그룹
# ==========================================
resource "aws_security_group" "rds" {
  name        = "stage-rds-sg"
  description = "Security group for Aurora PostgreSQL"
  vpc_id      = data.terraform_remote_state.vpc.outputs.vpc_id

  ingress {
    from_port       = 5432
    to_port         = 5432
    protocol        = "tcp"
    security_groups = [aws_security_group.app.id] # 오직 App 서버만 DB 접근 가능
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