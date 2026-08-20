output "trail_arn" {
  description = "ARN of the CloudTrail trail."
  value       = aws_cloudtrail.this.arn
}

output "trail_id" {
  description = "ID of the CloudTrail trail."
  value       = aws_cloudtrail.this.id
}

output "trail_name" {
  description = "Name of the CloudTrail trail."
  value       = aws_cloudtrail.this.name
}

output "trail_home_region" {
  description = "Region in which the trail was created."
  value       = aws_cloudtrail.this.home_region
}

output "s3_bucket_name" {
  description = "Name of the S3 bucket storing trail log files."
  value       = local.bucket_name
}

output "s3_bucket_arn" {
  description = "ARN of the S3 bucket storing trail log files."
  value       = local.bucket_arn
}

output "cloudwatch_log_group_name" {
  description = "Name of the CloudWatch log group, if created."
  value       = try(aws_cloudwatch_log_group.this[0].name, null)
}

output "cloudwatch_log_group_arn" {
  description = "ARN of the CloudWatch log group, if created."
  value       = try(aws_cloudwatch_log_group.this[0].arn, null)
}

output "cloudwatch_role_arn" {
  description = "ARN of the IAM role CloudTrail assumes to write to CloudWatch Logs, if created."
  value       = try(aws_iam_role.cloudwatch[0].arn, null)
}

output "kms_key_id" {
  description = "KMS key used to encrypt trail log files, if supplied."
  value       = var.kms_key_id
}
