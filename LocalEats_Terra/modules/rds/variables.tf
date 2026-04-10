variable "env" { type = string }
variable "instance_class" { type = string }

variable "db_name" { type = string }
variable "db_username" { type = string }
variable "db_password" { type = string }

# 방금 Security 계층을 추가하면서 새로 받기로 한 변수!
variable "db_sg_id" { type = string }

variable "vpc_id" { type = string }
variable "db_subnet_group_name" { type = string }