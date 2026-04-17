# ==========================================
# AWS Application Load Balancer 수정본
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

  # 2. 리스너 설정 (이 부분을 수정하세요!)
  listeners = {
    http-80 = {
      port     = 80
      protocol = "HTTP"

      # [중요] 아래 forward 블록만 남기고, 이전의 fixed_response 블록은 "삭제"해야 합니다!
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