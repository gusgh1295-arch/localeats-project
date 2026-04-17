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
# 2. 시작 템플릿 (Launch Template) - 골든 AMI 적용
# ==========================================
resource "aws_launch_template" "app" {
  name_prefix   = "${var.env}-django-lt-"
  image_id      = var.ami_id # 호출부에서 전달받은 ami-097ae6d3b77df772b 사용
  instance_type = var.instance_type

  vpc_security_group_ids = [var.app_sg_id]

  # 골든 AMI 내부의 설정 파일에 동적 변수(DB/Redis 주소 등)를 주입
  user_data = base64encode(templatefile("${path.module}/userdata.sh", {
    DB_HOST       = var.db_host
    REDIS_HOST    = var.redis_host
    MONITORING_IP = var.monitoring_ip
    efs_id = var.efs_id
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