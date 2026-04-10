variable "env" { default = "stage" }

# 유저님이 제공해주신 AMI ID 적용!
variable "ami_id" { default = "ami-00b3401e969d06397" }

variable "console_app_sg_id" {
  description = "콘솔에서 생성한 EC2(App)용 보안 그룹 ID"
  type        = string
  default     = "sg-0xxxxxxxxxxxxxxx" # 실제 ID 기입
}