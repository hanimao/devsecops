output "app_url" {
  value = "https://${module.iam.fqdn}"
}

output "github_actions_role_arn" {
  value = module.oidc.github_actions_role_arn
}

