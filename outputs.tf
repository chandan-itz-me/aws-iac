# -----------------------------------------------------------------------------
# Root composition outputs
# -----------------------------------------------------------------------------

output "vpc_id" {
  description = "ID of the created VPC."
  value       = module.vpc.vpc_id
}

output "public_subnet_ids" {
  description = "Public subnet IDs created by the networking composition."
  value       = module.subnets.public_subnets
}

output "private_subnet_ids" {
  description = "Private subnet IDs created by the networking composition."
  value       = module.subnets.private_subnets
}

output "artifact_bucket_arn" {
  description = "ARN of the application artifact bucket."
  value       = module.artifact_bucket.arn
}

output "lambda_function_arn" {
  description = "ARN of the Lambda function."
  value       = module.lambda.function_arn
}

output "lambda_execution_role_arn" {
  description = "ARN of the separately managed Lambda execution role."
  value       = module.lambda_execution_role.role_arn
}
