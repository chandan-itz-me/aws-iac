output "service_id" {
  description = "ID of the ECS service."
  value       = aws_ecs_service.this.id
}

output "service_name" {
  description = "Name of the ECS service."
  value       = aws_ecs_service.this.name
}

output "service_arn" {
  description = "ARN of the ECS service."
  value       = aws_ecs_service.this.id
}

output "task_definition_arn" {
  description = "ARN of the active task definition revision."
  value       = aws_ecs_task_definition.this.arn
}

output "task_definition_family" {
  description = "Family of the task definition."
  value       = aws_ecs_task_definition.this.family
}

output "task_definition_revision" {
  description = "Revision number of the task definition."
  value       = aws_ecs_task_definition.this.revision
}

output "log_group_name" {
  description = "Name of the CloudWatch log group used by the containers."
  value       = local.log_group_name
}

output "log_group_arn" {
  description = "ARN of the CloudWatch log group, if created by this module."
  value       = try(aws_cloudwatch_log_group.this[0].arn, null)
}

output "execution_role_arn" {
  description = "ARN of the task execution role in use."
  value       = local.execution_role_arn
}

output "execution_role_name" {
  description = "Name of the task execution role, if created by this module."
  value       = try(aws_iam_role.execution[0].name, null)
}

output "task_role_arn" {
  description = "ARN of the task role in use."
  value       = local.task_role_arn
}

output "task_role_name" {
  description = "Name of the task role, if created by this module."
  value       = try(aws_iam_role.task[0].name, null)
}

output "autoscaling_target_resource_id" {
  description = "Application Auto Scaling resource id of the service, if autoscaling is enabled."
  value       = try(aws_appautoscaling_target.this[0].resource_id, null)
}

output "autoscaling_policy_arns" {
  description = "Map of autoscaling policy keys to policy ARNs."
  value       = { for k, p in aws_appautoscaling_policy.this : k => p.arn }
}
