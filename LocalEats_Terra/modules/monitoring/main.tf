# 현재 리전 정보를 가져오기 위한 데이터 소스 (알람 ARN 조합에 필요)
data "aws_region" "current" {}

# ==========================================
# 1. AWS 공식 모듈을 활용한 EC2 프로비저닝
# ==========================================
module "ec2_instance" {
  source  = "terraform-aws-modules/ec2-instance/aws"
  version = "~> 5.6"

  name = "${var.env}-monitoring-server"

  instance_type          = var.instance_type
  vpc_security_group_ids = [var.console_sg_id]
  subnet_id              = var.subnet_id

  # 모니터링 데이터 유실 방지를 위한 넉넉한 EBS 볼륨
  root_block_device = [
    {
      volume_size = 50
      volume_type = "gp3"
    }
  ]

  tags = {
    Environment = var.env
    Role        = "Monitoring"
  }
}

# ==========================================
# 2. [Custom] 단일 EC2 셀프 힐링 시스템 (Auto Recovery)
# ==========================================
# AWS 물리적 하드웨어 장애(StatusCheckFailed_System) 발생 시, 
# 자동으로 인스턴스를 복구(Recover)시키는 CloudWatch 알람을 생성합니다.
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

  # 공식 모듈에서 만들어진 EC2의 ID를 가져와서 연결!
  dimensions = {
    InstanceId = module.ec2_instance.id
  }
}