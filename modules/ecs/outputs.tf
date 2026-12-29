output "alb_dns_name" {
  description = "ALBのDNS名（Route 53のAliasレコード用）"
  value       = aws_lb.api.dns_name
}

output "alb_zone_id" {
  description = "ALBのホストゾーンID（Route 53のAliasレコード用）"
  value       = aws_lb.api.zone_id
}

output "ecs_cluster_name" {
  description = "ECSクラスター名（ECS Exec実行用）"
  value       = aws_ecs_cluster.main.name
}

output "ecs_service_name" {
  description = "ECSサービス名（デプロイ・タスク確認用）"
  value       = aws_ecs_service.api.name
}

output "ecs_instance_security_group_id" {
  description = "ECS用EC2のセキュリティグループID（DB SGの厳密化用）"
  value       = aws_security_group.ecs_instance.id
}
