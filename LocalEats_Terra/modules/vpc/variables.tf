# ==========================================
# 공통 설정 (Common Variables)
# ==========================================

variable "env" {
  description = "인프라 환경 구분 (예: stage, prod)"
  type        = string
}

variable "vpc_name" {
  description = "생성할 VPC의 이름 (예: MyVPC)"
  type        = string
}

variable "vpc_cidr" {
  description = "VPC 전체 네트워크 IP 대역 (CIDR 블록, 예: 192.168.0.0/16)"
  type        = string
}

variable "azs" {
  description = "리소스가 배치될 AWS 가용 영역(AZ) 리스트 (고가용성을 위해 2개 이상 권장)"
  type        = list(string)
}


# ==========================================
# 네트워크 계층 설정 (Subnet Variables)
# ==========================================

variable "public_subnets" {
  description = "퍼블릭 서브넷 CIDR 리스트 (인터넷 게이트웨이와 연결됨. ALB, NAT Gateway 배치용)"
  type        = list(string)
}

variable "private_subnets" {
  description = "프라이빗 서브넷 CIDR 리스트 (NAT를 통해 외부로 나갈 수 있음. EC2/App 배치용)"
  type        = list(string)
}


# ==========================================
# 데이터/캐시 계층 설정 (Data Layer Variables)
# ==========================================

variable "database_subnets" {
  description = "데이터베이스 서브넷 CIDR 리스트 (외부 인터넷과 완벽히 격리. RDS 배치용)"
  type        = list(string)
}

variable "elasticache_subnets" {
  description = "캐시 서브넷 CIDR 리스트 (외부 인터넷과 완벽히 격리. Redis/Elasticache 배치용)"
  type        = list(string)
}