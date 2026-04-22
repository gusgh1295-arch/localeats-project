terraform {
  # 1. 테라폼 및 프로바이더 버전 설정
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "ap-northeast-2"
  profile = "localeats-admin"
}


