variable "env" {
  description = "환경 구분 (stage/prod)"
  type        = string
}

variable "instance_type" {
  description = "모니터링 서버 사양 (Prometheus/Grafana용)"
  type        = string
}

variable "subnet_id" {
  description = "모니터링 서버가 배치될 Private Subnet ID"
  type        = string
}

variable "console_sg_id" {
  description = "콘솔에서 생성한 모니터링 전용 보안 그룹 ID"
  type        = string
}