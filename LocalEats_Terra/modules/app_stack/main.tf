# ==========================================
# 0. Django SECRET_KEY 자동 생성 (추가)
# ==========================================
resource "random_password" "django_secret" {
  length           = 50
  special          = true
  override_special = "!@#$%^&*(-_=+)" # Django에서 안전한 특수문자
}

# ==========================================
# 1. ALB 대상 그룹 (Target Group) 및 리스너 규칙
# ==========================================
resource "aws_lb_target_group" "app_tg" {
  name_prefix = "dj-tg-"
  port        = 80
  protocol    = "HTTP"
  vpc_id      = var.vpc_id

  health_check {
    path                = "/" 
    protocol            = "HTTP"
    matcher             = "200"
    port                = "80"
    interval            = 30
    timeout             = 5
    healthy_threshold   = 2
    unhealthy_threshold = 2
  }

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_lb_listener_rule" "app_routing" {
  listener_arn = var.alb_listener_arn
  priority     = 100

  action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.app_tg.arn
  }

  condition {
    path_pattern {
      values = ["/*"]
    }
  }
}

# ==========================================
# 2. 시작 템플릿 (Launch Template) - 변수 확장 적용
# ==========================================
resource "aws_launch_template" "app" {
  name_prefix   = "${var.env}-django-lt-"
  image_id      = var.ami_id
  instance_type = var.instance_type

  vpc_security_group_ids = [var.app_sg_id]

  # 골든 AMI 내부의 .env 파일에 들어갈 모든 변수를 주입합니다.
  user_data = base64encode(templatefile("${path.module}/userdata.sh", {
    # 1. Django 핵심 설정
    django_secret_key = random_password.django_secret.result
    debug             = "False"
    alb_dns           = var.alb_dns_name # ALB DNS 주소 전달 필요
    allowed_hosts     = var.alb_dns_name

    # 2. DB 설정 (Master / Replica)
    db_name              = var.db_name
    db_user              = var.db_user
    db_password          = var.db_password
    db_host              = var.db_host
    db_readonly_host     = var.db_readonly_host
    db_readonly_user     = var.db_user
    db_readonly_password = var.db_password

    # 3. 인프라 및 외부 API
    redis_host          = var.redis_host
    monitoring_ip       = var.monitoring_ip
    efs_id              = var.efs_id
    naver_client_id     = var.naver_client_id
    naver_client_secret = var.naver_client_secret
    kakao_api_key       = var.kakao_api_key
  }))

  lifecycle {
    create_before_destroy = true
  }
}

# ==========================================
# 3. 오토 스케일링 그룹 (Auto Scaling Group)
# ==========================================
resource "aws_autoscaling_group" "app_asg" {
  name                = "${var.env}-django-asg"
  vpc_zone_identifier = var.private_subnets
  target_group_arns   = [aws_lb_target_group.app_tg.arn]

  min_size         = 2
  max_size         = 4
  desired_capacity = 2 # 기본 2대 실행

  launch_template {
    id      = aws_launch_template.app.id
    version = "$Latest"
  }

  tag {
    key                 = "Name"
    value               = "${var.env}-django-app"
    propagate_at_launch = true
  }
}