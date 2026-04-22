terraform {
  # 1. 테라폼 및 프로바이더 버전 설정
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  # 2. 상태 저장소 설정 (Backend)
  backend "s3" {
    bucket         = "localeats-state-bucket-03301-2026-0422"
    key            = "stage/vpc/terraform.tfstate" # 환경/모듈별로 상태 격리
    region         = "ap-northeast-2"
    dynamodb_table = "terraform-up-and-running-locks"
    encrypt        = true
  }
}

provider "aws" {
  region = "ap-northeast-2"
  profile = "localeats-admin" # 서울 리전

  # 모든 리소스에 공통으로 붙을 태그 자동 적용
  default_tags {
    tags = {
      Environment = "stage"
      Project     = "localeats"
      ManagedBy   = "Terraform"
    }
  }
}

