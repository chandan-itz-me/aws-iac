output "log_group_names" {
  description = "Map of log group key to log group name."
  value       = { for k, g in aws_cloudwatch_log_group.this : k => g.name }
}

output "log_group_arns" {
  description = "Map of log group key to log group ARN."
  value       = { for k, g in aws_cloudwatch_log_group.this : k => g.arn }
}

output "log_stream_names" {
  description = "Map of log stream key to log stream name."
  value       = { for k, s in aws_cloudwatch_log_stream.this : k => s.name }
}

output "metric_filter_ids" {
  description = "Map of metric filter key to metric filter id."
  value       = { for k, f in aws_cloudwatch_log_metric_filter.this : k => f.id }
}

output "subscription_filter_ids" {
  description = "Map of subscription filter key to subscription filter id."
  value       = { for k, f in aws_cloudwatch_log_subscription_filter.this : k => f.id }
}

output "query_definition_ids" {
  description = "Map of query definition key to query definition id."
  value       = { for k, q in aws_cloudwatch_query_definition.this : k => q.query_definition_id }
}

output "resource_policy_name" {
  description = "Name of the CloudWatch Logs resource policy, if created."
  value       = try(aws_cloudwatch_log_resource_policy.this[0].policy_name, null)
}
