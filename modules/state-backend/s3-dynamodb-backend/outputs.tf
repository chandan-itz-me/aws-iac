output "bucket_id" {
  description = "Name of the Terraform state bucket."
  value       = aws_s3_bucket.state.id
}

output "bucket_arn" {
  description = "ARN of the Terraform state bucket."
  value       = aws_s3_bucket.state.arn
}

output "bucket_region" {
  description = "Region the state bucket was created in."
  value       = aws_s3_bucket.state.region
}

output "dynamodb_table_name" {
  description = "Name of the state lock table, if created."
  value       = try(aws_dynamodb_table.lock[0].name, null)
}

output "dynamodb_table_arn" {
  description = "ARN of the state lock table, if created."
  value       = try(aws_dynamodb_table.lock[0].arn, null)
}

output "kms_key_arn" {
  description = "ARN of the KMS key protecting the backend, created or supplied."
  value       = local.kms_key_arn
}

output "kms_alias_name" {
  description = "Alias of the created KMS key, if any."
  value       = try(aws_kms_alias.this[0].name, null)
}

output "runner_policy_arn" {
  description = "ARN of the Terraform runner IAM policy, if created."
  value       = try(aws_iam_policy.runner[0].arn, null)
}

output "backend_config" {
  description = "Values to paste into a terraform backend \"s3\" block."
  value = {
    bucket         = aws_s3_bucket.state.id
    key            = var.state_key
    region         = local.region
    dynamodb_table = try(aws_dynamodb_table.lock[0].name, "")
    encrypt        = "true"
  }
}
