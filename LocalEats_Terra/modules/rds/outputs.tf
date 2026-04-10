# ==========================================
# 애플리케이션 연동을 위한 접속 정보 출력
# ==========================================

output "cluster_endpoint" {
  description = "Aurora 클러스터 쓰기/읽기(Primary) 접속 엔드포인트 주소"
  value       = module.aurora.cluster_endpoint
}

output "cluster_reader_endpoint" {
  description = "Aurora 클러스터 읽기 전용(Reader) 엔드포인트 주소 (조회 트래픽 분산용)"
  value       = module.aurora.cluster_reader_endpoint
}

output "cluster_port" {
  description = "Aurora 클러스터 접속 포트 번호"
  value       = module.aurora.cluster_port
}