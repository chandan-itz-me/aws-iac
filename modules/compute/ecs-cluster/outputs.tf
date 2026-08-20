output "cluster_id" {
  description = "ID of the ECS cluster."
  value       = aws_ecs_cluster.this.id
}

output "cluster_arn" {
  description = "ARN of the ECS cluster."
  value       = aws_ecs_cluster.this.arn
}

output "cluster_name" {
  description = "Name of the ECS cluster."
  value       = aws_ecs_cluster.this.name
}

output "capacity_provider_names" {
  description = "All capacity providers registered with the cluster."
  value       = local.capacity_providers
}

output "ec2_capacity_provider_arns" {
  description = "Map of EC2 capacity provider key to capacity provider ARN."
  value       = { for k, v in aws_ecs_capacity_provider.this : k => v.arn }
}

output "log_group_name" {
  description = "Name of the CloudWatch log group created by this module, if any."
  value       = try(aws_cloudwatch_log_group.this[0].name, null)
}

output "log_group_arn" {
  description = "ARN of the CloudWatch log group created by this module, if any."
  value       = try(aws_cloudwatch_log_group.this[0].arn, null)
}
