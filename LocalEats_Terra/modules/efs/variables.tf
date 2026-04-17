variable "env" { type = string }
variable "name" { type = string }
variable "vpc_id" { type = string }
variable "subnet_ids" { type = list(string) }
variable "efs_sg_id" { type = string } # 보안 그룹 단계에서 생성된 ID