variable "env" {
  description = "인프라 환경을 구분하는 이름 (예: stage, prod, dev)"
  type        = string
}

variable "instance_type" {
  description = "모니터링 서버(EC2)의 인스턴스 사양 (권장: t3.medium 이상)"
  type        = string
}

variable "console_sg_id" {
  description = "모니터링 서버에 적용할 보안 그룹 ID (Grafana 3000, Prometheus 9090 포트 허용 필요)"
  type        = string
}

variable "subnet_id" {
  description = "모니터링 서버가 배치될 Private 또는 Public 서브넷 ID"
  type        = string
}

variable "app_private_ip" {
  description = "감시 대상인 App 서버의 Private IP (Prometheus scrape target 설정에 사용)"
  type        = string
}