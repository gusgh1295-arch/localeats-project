variable "env" { type = string }
variable "vpc_id" { type = string }
variable "private_subnets" { type = list(string) }

# [컴퓨팅 설정]
variable "ami_id" { type = string }
variable "instance_type" { type = string }
variable "app_sg_id" { type = string }

# [ALB 연동]
variable "alb_listener_arn" { type = string }

# [환경 변수용 (userdata에 주입할 값들)]
variable "db_host" { type = string }
variable "redis_host" { type = string }
variable "monitoring_ip" { type = string }

variable "efs_id" {
  description = "EFS ID for mounting in UserData"
  type        = string
}