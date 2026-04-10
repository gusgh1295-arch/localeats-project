# ==========================================
# 1. ALB 대상 그룹 (Target Group) 및 리스너 규칙 생성
# ==========================================
resource "aws_lb_target_group" "app_tg" {
  name     = "${var.env}-django-tg"
  port     = 8000 # Django 기본 포트
  protocol = "HTTP"
  vpc_id   = var.vpc_id

  health_check {
    path                = "/health/" # Django에 헬스체크 엔드포인트가 있다고 가정
    protocol            = "HTTP"
    matcher             = "200"
    interval            = 30
    timeout             = 5
    healthy_threshold   = 2
    unhealthy_threshold = 2
  }
}

# ALB의 기본 리스너에 '이 타겟 그룹으로 트래픽을 보내라'는 규칙 추가
resource "aws_lb_listener_rule" "app_routing" {
  listener_arn = var.alb_listener_arn
  priority     = 100

  action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.app_tg.arn
  }

  condition {
    path_pattern {
      values = ["/*"] # 모든 트래픽을 Django로 전달
    }
  }
}

# ==========================================
# 2. 시작 템플릿 (Launch Template)
# ==========================================
resource "aws_launch_template" "app" {
  name_prefix   = "${var.env}-django-lt-"
  image_id      = var.ami_id
  instance_type = var.instance_type

  vpc_security_group_ids = [var.app_sg_id]

  # userdata.sh 파일을 읽어와서 테라폼 변수들을 스크립트 내부로 치환하여 주입합니다.
  user_data = base64encode(templatefile("${path.module}/userdata.sh", {
    DB_HOST       = var.db_host
    REDIS_HOST    = var.redis_host
    MONITORING_IP = var.monitoring_ip
    NODE_EXPORTER_VER  = "1.8.2"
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

  min_size         = 2 # 고가용성을 위해 최소 2대 유지
  max_size         = 4 # 트래픽 폭주 시 최대 4대까지 확장
  desired_capacity = 2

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