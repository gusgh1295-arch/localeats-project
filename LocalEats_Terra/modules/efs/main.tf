# 1. 외부 표준 모듈을 사용하여 EFS 생성 (보안 그룹은 외부에서 주입받음)
module "efs" {
  source  = "terraform-aws-modules/efs/aws"
  version = "~> 1.6.0"

  # 파일 시스템 식별 이름 및 암호화 설정
  name           = "${var.env}-${var.name}-efs"
  creation_token = "${var.env}-${var.name}-efs"
  encrypted      = true

  # 2. 보안 그룹 직접 생성 안 함 (stage/Security에서 만든 ID 사용)
  create_security_group = false

  # 3. 가용 영역별 마운트 타겟 설정
  # 제공된 private_subnets 각각에 마운트 포인트를 생성합니다.
  mount_targets = {
    for i, subnet_id in var.subnet_ids :
    "az${i}" => {
      subnet_id       = subnet_id
      security_groups = [var.efs_sg_id] # Security 단계에서 주입받은 SG 사용
    }
  }

  # 4. 액세스 포인트 설정 (Django 미디어 파일 루트 경로 지정)
  access_points = {
    media = {
      name = "media-storage"
      posix_user = {
        gid = 1000
        uid = 1000
      }
      root_directory = {
        path = "/media" # EFS 내부의 논리적 경로
        creation_info = {
          owner_gid   = 1000
          owner_uid   = 1000
          permissions = "755"
        }
      }
    }
  }

  tags = {
    Name = "${var.env}-${var.name}-efs"
    Env  = var.env
  }
}