output "frontend_bucket_name" {
  value = aws_s3_bucket.frontend.bucket
}

output "cloudfront_domain_name" {
  value = aws_cloudfront_distribution.frontend.domain_name
}

output "cloudfront_distribution_id" {
  value = aws_cloudfront_distribution.frontend.id
}

output "api_repository_url" {
  value = aws_ecr_repository.api.repository_url
}

output "github_deploy_role_arn" {
  value = aws_iam_role.github_deploy.arn
}

output "github_frontend_deploy_role_arn" {
  value = aws_iam_role.github_frontend_deploy.arn
}

output "ecr_repository_name" {
  value = aws_ecr_repository.api.name
}

output "lambda_function_name" {
  value = aws_lambda_function.api.function_name
}

output "route53_zone_name_servers" {
  value = aws_route53_zone.main.name_servers
}

output "cognito_user_pool_id" {
  value = aws_cognito_user_pool.admin.id
}

output "cognito_admin_client_id" {
  value = aws_cognito_user_pool_client.admin_android.id
}

output "cognito_domain" {
  value = "https://${aws_cognito_user_pool_domain.admin.domain}.auth.ap-southeast-1.amazoncognito.com"
}
