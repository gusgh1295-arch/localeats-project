variable "env" {
  default = "stage"
}

variable "vpc_name" {
  default = "MyVPC"
}

variable "vpc_cidr" {
  default = "192.168.0.0/16"
}

variable "azs" {
  default = ["ap-northeast-2a", "ap-northeast-2c"]
}

# MyVPC-Public-rtb (IGW 연결)
variable "public_subnets" {
  default = ["192.168.1.0/24", "192.168.2.0/24"]
}

# MyVPC-Private-rtb (NAT 연결 - App 계층)
variable "private_subnets" {
  default = ["192.168.10.0/24", "192.168.20.0/24"]
}

# MyVPC-DB-rtb (격리 - RDS 계층)
variable "database_subnets" {
  default = ["192.168.30.0/24", "192.168.40.0/24"]
}

# MyVPC-Redis-rtb (격리 - Redis 계층)
variable "elasticache_subnets" {
  default = ["192.168.50.0/24", "192.168.60.0/24"]
}


