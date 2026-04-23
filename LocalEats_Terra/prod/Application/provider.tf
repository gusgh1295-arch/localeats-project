terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  backend "s3" {
    bucket         = "localeats-state-bucket-03301-2026-0423"
    key            = "stage/application/terraform.tfstate" # ★ 애플리케이션 전용 상태 격리
    region         = "ap-northeast-2"
    dynamodb_table = "terraform-up-and-running-locks"
    encrypt        = true
  }
}

provider "aws" {
  region = "ap-northeast-2"
  profile = "localeats-admin"

  default_tags {
    tags = {
      Environment = "stage"
      Project     = "localeats"
      ManagedBy   = "Terraform"
    }
  }
}