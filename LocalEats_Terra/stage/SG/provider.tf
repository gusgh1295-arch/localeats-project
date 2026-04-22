terraform {
  backend "s3" {
    bucket         = "localeats-state-bucket-03301-2026-0422"
    key            = "stage/security/terraform.tfstate" # Security 전용 상태 격리
    region         = "ap-northeast-2"
    dynamodb_table = "terraform-up-and-running-locks"
    encrypt        = true
  }
}

provider "aws" {
  region = "ap-northeast-2"
  profile = "localeats-admin"
}

