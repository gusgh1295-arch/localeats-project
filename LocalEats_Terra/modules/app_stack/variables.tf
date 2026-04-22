variable "env" { type = string }
variable "vpc_id" { type = string }
variable "private_subnets" { type = list(string) }

# [컴퓨팅 설정]
variable "ami_id" { type = string }
variable "instance_type" { type = string }
variable "app_sg_id" { type = string }

# [ALB 연동]
variable "alb_listener_arn" { type = string }

# [비민감 인프라 변수 - templatefile에 직접 주입]
variable "db_host" { type = string }
variable "db_readonly_host" { type = string }
variable "db_name" { type = string }
variable "db_user" { type = string }
variable "db_readonly_user" { type = string }
variable "debug" {
  type    = string
  default = "False"
}
variable "allowed_hosts" { type = string }
variable "alb_dns" { type = string }

# [Secrets Manager - 민감값은 ARN만 전달]
variable "db_secret_arn" {
  description = "Aurora Secrets Manager 시크릿 ARN (DB 패스워드 조회용)"
  type        = string
}
variable "app_secret_arn" {
  description = "앱 시크릿 ARN (SECRET_KEY, API 키, 이메일 등)"
  type        = string
}
