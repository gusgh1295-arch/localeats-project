output "alb_sg_id" { value = aws_security_group.alb.id }
output "monitoring_sg_id" { value = aws_security_group.monitoring.id }
output "app_sg_id" { value = aws_security_group.app.id }
output "rds_sg_id" { value = aws_security_group.rds.id }
output "redis_sg_id" { value = aws_security_group.redis.id }
output "efs_sg_id" {value = aws_security_group.efs.id}