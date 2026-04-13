# ==========================================
# AWS Application Load Balancer 생성
# ==========================================
module "alb" {
  source  = "terraform-aws-modules/alb/aws"
  version = "~> 9.0"
  # 외부모듈 사용
  name = "${var.env}-${var.alb_name}"

  load_balancer_type = "application"

  vpc_id  = var.vpc_id
  subnets = var.public_subnets

  enable_deletion_protection = false
  # [보안 그룹] 콘솔 자원 주입
  create_security_group = false
  security_groups       = [var.console_alb_sg_id]

  # [리스너 설정] 80포트로 들어오는 트래픽을 처리합니다.
  # (HTTPS/443은 인증서 준비 후 추가 가능)
  listeners = {
    http-80 = {
      port     = 80
      protocol = "HTTP"
      
      # 우선은 기본 응답(Fixed Response)으로 설정하고,
      # 나중에 EC2(App) 계층에서 이 리스너에 타겟 그룹을 연결(Forward)합니다.
      fixed_response = {
        content_type = "text/plain"
        message_body = "Fixed message: Application is being deployed..."
        status_code  = "200"
      }
    }
  }

  tags = {
    Environment = var.env
    ManagedBy   = "Terraform"
  }
}