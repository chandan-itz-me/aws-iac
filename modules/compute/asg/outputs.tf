output "autoscaling_group_id" {
  description = "ID of the auto scaling group."
  value       = aws_autoscaling_group.this.id
}

output "autoscaling_group_name" {
  description = "Name of the auto scaling group."
  value       = aws_autoscaling_group.this.name
}

output "autoscaling_group_arn" {
  description = "ARN of the auto scaling group."
  value       = aws_autoscaling_group.this.arn
}

output "availability_zones" {
  description = "Availability zones the auto scaling group spans."
  value       = aws_autoscaling_group.this.availability_zones
}

output "launch_template_id" {
  description = "ID of the launch template."
  value       = aws_launch_template.this.id
}

output "launch_template_arn" {
  description = "ARN of the launch template."
  value       = aws_launch_template.this.arn
}

output "launch_template_latest_version" {
  description = "Latest version number of the launch template."
  value       = aws_launch_template.this.latest_version
}

output "scaling_policy_arns" {
  description = "Map of scaling policy key to policy ARN."
  value       = { for k, v in aws_autoscaling_policy.this : k => v.arn }
}

output "scheduled_action_arns" {
  description = "Map of scheduled action key to schedule ARN."
  value       = { for k, v in aws_autoscaling_schedule.this : k => v.arn }
}
