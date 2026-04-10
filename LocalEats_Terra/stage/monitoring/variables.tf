variable "env" {
  default = "stage"
}

variable "console_monitoring_sg_id" {
  description = "모니터링 서버용 보안 그룹 ID"
  type        = string
  default     = "sg-0xxxxxxxxxxxxxxx" # 실제 콘솔 ID 기입
}