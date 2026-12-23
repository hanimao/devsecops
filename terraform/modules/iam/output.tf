output "certificate_arn" {
    value = aws_acm_certificate_validation.app.certificate_arn
}

output "zone_id" {
  value = data.aws_route53_zone.main.zone_id
}

output "fqdn" {
  value = aws_route53_record.app.fqdn
}

output "secret_arn" {
  value = aws_secretsmanager_secret.app.arn
}

output "ecs_execution_role_arn" {
  value = aws_iam_role.ecs_execution.arn
}

output "ecs_task_role_arn" {
  value = aws_iam_role.ecs_task.arn
}