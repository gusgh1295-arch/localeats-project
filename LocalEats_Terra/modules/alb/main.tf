# ==========================================
# AWS Application Load Balancer
# ==========================================
module "alb" {
  source  = "terraform-aws-modules/alb/aws"
  version = "~> 9.0"

  name = "${var.env}-${var.alb_name}"
  load_balancer_type = "application"

  vpc_id  = var.vpc_id
  subnets = var.public_subnets

  enable_deletion_protection = false
  create_security_group      = false
  security_groups            = [var.console_alb_sg_id]

  # 1. 대상 그룹 정의 (기존 유지)
  target_groups = {
    ex-tg = {
      name_prefix      = "stg-"
      protocol         = "HTTP"
      port             = 80
      target_type      = "instance"
      health_check = {
        enabled             = true
        path                = "/"
        port                = "traffic-port"
      }
      create_attachment = false
    }
  }

  # 2. 리스너 설정
  listeners = {
    http-80 = {
      port     = 80
      protocol = "HTTP"
      forward = {
        target_group_key = "ex-tg"
      }
    }
  }

  tags = {
    Environment = var.env
    ManagedBy   = "Terraform"
  }
}
