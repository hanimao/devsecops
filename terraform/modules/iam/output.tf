output "certificate_arn" {
    value = aws_acm_certificate_validation.app.certificate_arn
}

output "zone_id" {
  value = data.aws_route53_zone.main.zone_id
}

output "fqdn" {
  value = var.domain_name
}