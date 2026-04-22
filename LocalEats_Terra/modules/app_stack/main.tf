# ==========================================
# 0. EC2 IAM 역할 (Secrets Manager + CloudWatch + SSM Session Manager)
# ==========================================
resource "aws_iam_role" "ec2_role" {
  name = "${var.env}-django-ec2-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "ec2.amazonaws.com" }
      Action    = "sts:AssumeRole"
    }]
  })

  tags = {
    Environment = var.env
    ManagedBy   = "Terraform"
  }
}

# Secrets Manager: DB 패스워드 + 앱 시크릿 읽기 권한
resource "aws_iam_role_policy" "secrets_policy" {
  name = "${var.env}-django-secrets-policy"
  role = aws_iam_role.ec2_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = ["secretsmanager:GetSecretValue"]
        Resource = [var.db_secret_arn, var.app_secret_arn]
      },
      {
        Effect   = "Allow"
        Action   = ["kms:Decrypt"]
        Resource = ["*"]
      }
    ]
  })
}

# CloudWatch Agent 권한
resource "aws_iam_role_policy_attachment" "cloudwatch" {
  role       = aws_iam_role.ec2_role.name
  policy_arn = "arn:aws:iam::aws:policy/CloudWatchAgentServerPolicy"
}

# SSM Session Manager 권한 (EC2 콘솔 접속용)
resource "aws_iam_role_policy_attachment" "ssm_core" {
  role       = aws_iam_role.ec2_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

resource "aws_iam_instance_profile" "ec2_profile" {
  name = "${var.env}-django-ec2-profile"
  role = aws_iam_role.ec2_role.name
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
# 2. 시작 템플릿 (Launch Template)
# ==========================================
resource "aws_launch_template" "app" {
  name_prefix   = "${var.env}-django-lt-"
  image_id      = var.ami_id
  instance_type = var.instance_type

  vpc_security_group_ids = [var.app_sg_id]

  iam_instance_profile {
    name = aws_iam_instance_profile.ec2_profile.name
  }

  # 비민감 인프라 값만 직접 주입, 민감값은 ARN으로 전달해 런타임에 Secrets Manager에서 조회
  user_data = base64encode(templatefile("${path.module}/runtime_init.sh", {
    db_host          = var.db_host
    db_readonly_host = var.db_readonly_host
    db_name          = var.db_name
    db_user          = var.db_user
    db_readonly_user = var.db_readonly_user
    debug            = var.debug
    allowed_hosts    = var.allowed_hosts
    alb_dns          = var.alb_dns
    DB_SECRET_ARN    = var.db_secret_arn
    APP_SECRET_ARN   = var.app_secret_arn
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
