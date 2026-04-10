# ==========================================
# 1. Redis 파라미터 그룹 (엔진 설정)
# ==========================================
resource "aws_elasticache_parameter_group" "this" {
  name        = "${var.env}-${var.cluster_id}-pg"
  family      = "redis7" # Redis 7.x 버전 패밀리 지정
  description = "Custom parameter group for ${var.env} Redis"

  # 필요시 여기에 maxmemory-policy 등 Redis 튜닝 파라미터를 추가할 수 있습니다.
  # Django Celery 사용 시 일반적으로 기본값을 유지하거나 volatile-lru를 사용합니다.
}

# ==========================================
# 2. Redis 복제 그룹 (실제 클러스터 인스턴스)
# ==========================================
resource "aws_elasticache_replication_group" "this" {
  replication_group_id = "${var.env}-${var.cluster_id}"
  description          = "Elasticache Redis cluster for Django application"
  
  # 엔진 및 사양 설정
  engine         = "redis"
  engine_version = "7.1"
  port           = 6379
  node_type      = var.node_type

  # 파라미터 및 네트워크 연결
  parameter_group_name = aws_elasticache_parameter_group.this.name
  subnet_group_name    = var.elasticache_subnet_group_name
  security_group_ids   = [var.security_group_ids]

  # [스테이징 최적화] 비용 절감을 위해 단일 노드로 구성 (운영 환경은 2개 이상 권장)
  num_cache_clusters         = 1
  automatic_failover_enabled = false # 노드가 1개이므로 failover(자동 복구) 비활성화

  # 유지보수 및 백업 (스테이징에서는 스냅샷 비활성화)
  maintenance_window = "sun:05:00-sun:09:00"
  snapshot_retention_limit = 0

  tags = {
    Environment = var.env
    ManagedBy   = "Terraform"
  }
}