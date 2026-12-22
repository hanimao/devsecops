output "cluster_name" {
  value = aws_ecs_cluster.main.name
}

output "service_name" {
  value = aws_ecs_service.app.name
}

output "secret_arn" {
  value = aws_secretsmanager_secret.app.arn
}