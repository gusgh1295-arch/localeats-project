data "aws_region" "current" {}

# ==========================================
# 1. AWS 공식 모듈을 활용한 EC2 프로비저닝
# ==========================================
module "ec2_instance" {
  source  = "terraform-aws-modules/ec2-instance/aws"
  version = "~> 5.6"

  name = "${var.env}-monitoring-server"
  ami                    = "ami-0c003e98ceffee43e"
  instance_type          = var.instance_type
  vpc_security_group_ids = [var.console_sg_id]
  subnet_id              = var.subnet_id

  # 외부 userdata.sh 파일을 불러오고 변수를 주입
  user_data = templatefile("${path.module}/userdata.sh", {
    app_private_ip = var.app_private_ip
  })

  root_block_device = [
    {
      volume_size = 50
      volume_type = "gp3"
    }
  ]

  tags = {
    Environment = var.env
    Role         = "Monitoring"
  }
}

# ==========================================
# 2. [Custom] 단일 EC2 셀프 힐링 시스템 (Auto Recovery)
# ==========================================
resource "aws_cloudwatch_metric_alarm" "auto_recover" {
  alarm_name          = "${var.env}-monitoring-auto-recovery"
  namespace           = "AWS/EC2"
  evaluation_periods  = 2
  period              = 60
  alarm_description   = "모니터링 서버 물리적 장애 발생 시 자동 복구 트리거"
  alarm_actions       = ["arn:aws:automate:${data.aws_region.current.name}:ec2:recover"]

  statistic           = "Minimum"
  comparison_operator = "GreaterThanThreshold"
  threshold           = 0
  metric_name         = "StatusCheckFailed_System"

  dimensions = {
    InstanceId = module.ec2_instance.id
  }
}

