output "function_arn" {
  description = "ARN of the Lambda function."
  value       = aws_lambda_function.this.arn
}

output "function_qualified_arn" {
  description = "ARN of the Lambda function including the published version."
  value       = aws_lambda_function.this.qualified_arn
}

output "function_name" {
  description = "Name of the Lambda function."
  value       = aws_lambda_function.this.function_name
}

output "function_version" {
  description = "Latest published version of the Lambda function."
  value       = aws_lambda_function.this.version
}

output "invoke_arn" {
  description = "ARN used by API Gateway and other integrations to invoke the function."
  value       = aws_lambda_function.this.invoke_arn
}

output "alias_arn" {
  description = "ARN of the alias, if created."
  value       = try(aws_lambda_alias.this[0].arn, null)
}

output "alias_name" {
  description = "Name of the alias, if created."
  value       = try(aws_lambda_alias.this[0].name, null)
}

output "role_arn" {
  description = "ARN of the execution role used by the function."
  value       = local.role_arn
}

output "role_name" {
  description = "Name of the execution role created by this module, if any."
  value       = local.role_name
}

output "log_group_name" {
  description = "Name of the CloudWatch log group created by this module, if any."
  value       = try(aws_cloudwatch_log_group.this[0].name, null)
}

output "log_group_arn" {
  description = "ARN of the CloudWatch log group created by this module, if any."
  value       = try(aws_cloudwatch_log_group.this[0].arn, null)
}

output "function_url" {
  description = "HTTPS endpoint of the function URL, if created."
  value       = try(aws_lambda_function_url.this[0].function_url, null)
}

output "event_source_mapping_uuids" {
  description = "Map of event source mapping key to mapping UUID."
  value       = { for k, v in aws_lambda_event_source_mapping.this : k => v.uuid }
}
