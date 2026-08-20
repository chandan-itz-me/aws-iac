output "bus_name" {
  description = "Name of the event bus used by this module."
  value       = local.bus_name
}

output "bus_arn" {
  description = "ARN of the event bus used by this module."
  value       = local.bus_arn
}

output "rule_arns" {
  description = "Map of rule key to rule ARN."
  value       = { for k, r in aws_cloudwatch_event_rule.this : k => r.arn }
}

output "rule_names" {
  description = "Map of rule key to rule name."
  value       = { for k, r in aws_cloudwatch_event_rule.this : k => r.name }
}

output "target_ids" {
  description = "Map of target key to the target id registered on the rule."
  value       = { for k, t in aws_cloudwatch_event_target.this : k => t.target_id }
}

output "target_role_arn" {
  description = "ARN of the module-created EventBridge target role, if created."
  value       = try(aws_iam_role.target[0].arn, null)
}

output "target_role_name" {
  description = "Name of the module-created EventBridge target role, if created."
  value       = try(aws_iam_role.target[0].name, null)
}

output "archive_arns" {
  description = "Map of archive key to archive ARN."
  value       = { for k, a in aws_cloudwatch_event_archive.this : k => a.arn }
}

output "schedule_arns" {
  description = "Map of schedule key to schedule ARN."
  value       = { for k, s in aws_scheduler_schedule.this : k => s.arn }
}
