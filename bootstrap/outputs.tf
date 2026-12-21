output "oidc_provider_arn" {
  value = aws_iam_openid_connect_provider.github.arn
}

output "plan_role_arn" {
  description = "Set this as the AWS_PLAN_ROLE_ARN repository variable"
  value       = aws_iam_role.plan.arn
}
