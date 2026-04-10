output "stage_vpc_id" {
  value = module.vpc.vpc_id
}

output "stage_public_subnets" {
  value = module.vpc.public_subnet_ids
}

output "stage_nat_public_ip" {
  value = module.vpc.nat_gateway_ip
}