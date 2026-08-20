output "api_id" {
  description = "ID of the API."
  value       = try(one(aws_apigatewayv2_api.this[*].id), one(aws_api_gateway_rest_api.this[*].id), null)
}

output "api_endpoint" {
  description = "Default endpoint of the API."
  value       = try(one(aws_apigatewayv2_api.this[*].api_endpoint), one(aws_api_gateway_stage.this[*].invoke_url), null)
}

output "api_arn" {
  description = "ARN of the API."
  value       = try(one(aws_apigatewayv2_api.this[*].arn), one(aws_api_gateway_rest_api.this[*].arn), null)
}

output "execution_arn" {
  description = "Execution ARN used when granting invoke permissions to integrations."
  value       = try(one(aws_apigatewayv2_api.this[*].execution_arn), one(aws_api_gateway_rest_api.this[*].execution_arn), null)
}

output "stage_name" {
  description = "Name of the deployed stage."
  value       = try(one(aws_apigatewayv2_stage.this[*].name), one(aws_api_gateway_stage.this[*].stage_name), null)
}

output "stage_arn" {
  description = "ARN of the deployed stage."
  value       = try(one(aws_apigatewayv2_stage.this[*].arn), one(aws_api_gateway_stage.this[*].arn), null)
}

output "stage_invoke_url" {
  description = "Invoke URL of the deployed stage."
  value       = try(one(aws_apigatewayv2_stage.this[*].invoke_url), one(aws_api_gateway_stage.this[*].invoke_url), null)
}

output "domain_name" {
  description = "Custom domain name, if created."
  value       = try(one(aws_apigatewayv2_domain_name.this[*].domain_name), null)
}

output "domain_name_regional_domain_name" {
  description = "Regional domain name of the custom domain, for Route53 alias records."
  value       = try(one(aws_apigatewayv2_domain_name.this[*].domain_name_configuration[0].target_domain_name), null)
}

output "domain_name_regional_zone_id" {
  description = "Regional hosted zone ID of the custom domain, for Route53 alias records."
  value       = try(one(aws_apigatewayv2_domain_name.this[*].domain_name_configuration[0].hosted_zone_id), null)
}

output "integration_ids" {
  description = "Map of integration key to integration ID."
  value       = { for k, i in aws_apigatewayv2_integration.this : k => i.id }
}

output "authorizer_ids" {
  description = "Map of authorizer name to authorizer ID."
  value       = { for k, a in aws_apigatewayv2_authorizer.this : k => a.id }
}

output "log_group_name" {
  description = "Name of the access log group, if created."
  value       = try(one(aws_cloudwatch_log_group.this[*].name), null)
}

output "log_group_arn" {
  description = "ARN of the access log group, if created."
  value       = try(one(aws_cloudwatch_log_group.this[*].arn), null)
}
