output "metric_alarm_arns" {
  description = "Map of alarm key to metric alarm ARN."
  value       = { for k, a in aws_cloudwatch_metric_alarm.this : k => a.arn }
}

output "metric_alarm_names" {
  description = "Map of alarm key to metric alarm name."
  value       = { for k, a in aws_cloudwatch_metric_alarm.this : k => a.alarm_name }
}

output "composite_alarm_arns" {
  description = "Map of alarm key to composite alarm ARN."
  value       = { for k, a in aws_cloudwatch_composite_alarm.this : k => a.arn }
}

output "composite_alarm_names" {
  description = "Map of alarm key to composite alarm name."
  value       = { for k, a in aws_cloudwatch_composite_alarm.this : k => a.alarm_name }
}

output "dashboard_arns" {
  description = "Map of dashboard key to dashboard ARN."
  value       = { for k, d in aws_cloudwatch_dashboard.this : k => d.dashboard_arn }
}

output "dashboard_names" {
  description = "Map of dashboard key to dashboard name."
  value       = { for k, d in aws_cloudwatch_dashboard.this : k => d.dashboard_name }
}
