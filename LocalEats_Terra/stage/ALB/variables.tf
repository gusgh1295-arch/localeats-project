variable "env" {
  type    = string
  default = "stage"
}

variable "console_alb_sg_id" {
  description = "콘솔에서 생성한 ALB 보안그룹 ID"
  type    = string
  default = "sg-0xxxxxxxxxxxxxxx" # 실제 ID로 변경
}