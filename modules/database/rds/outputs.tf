output "endpoint" {
  description = "Connection endpoint of the instance, or the writer endpoint of the cluster."
  value       = try(aws_rds_cluster.this[0].endpoint, aws_db_instance.this[0].endpoint, null)
}

output "reader_endpoint" {
  description = "Read-only endpoint of the Aurora cluster, if created."
  value       = try(aws_rds_cluster.this[0].reader_endpoint, null)
}

output "port" {
  description = "Port the database listens on."
  value       = try(aws_rds_cluster.this[0].port, aws_db_instance.this[0].port, null)
}

output "arn" {
  description = "ARN of the instance or cluster."
  value       = try(aws_rds_cluster.this[0].arn, aws_db_instance.this[0].arn, null)
}

output "identifier" {
  description = "Identifier of the instance or cluster."
  value       = try(aws_rds_cluster.this[0].cluster_identifier, aws_db_instance.this[0].identifier, null)
}

output "resource_id" {
  description = "Immutable resource ID of the instance or cluster, used for IAM database authentication."
  value       = try(aws_rds_cluster.this[0].cluster_resource_id, aws_db_instance.this[0].resource_id, null)
}

output "master_user_secret_arn" {
  description = "ARN of the Secrets Manager secret holding the master user password, when RDS manages it."
  value       = try(aws_rds_cluster.this[0].master_user_secret[0].secret_arn, aws_db_instance.this[0].master_user_secret[0].secret_arn, null)
  sensitive   = true
}

output "db_subnet_group_name" {
  description = "Name of the DB subnet group used by the database."
  value       = local.db_subnet_group_name
}

output "parameter_group_name" {
  description = "Name of the DB parameter group used by the database."
  value       = local.db_parameter_group_name
}

output "cluster_parameter_group_name" {
  description = "Name of the Aurora cluster parameter group used by the cluster."
  value       = local.db_cluster_parameter_group
}

output "monitoring_role_arn" {
  description = "ARN of the enhanced monitoring IAM role, if used."
  value       = local.monitoring_role_arn
}

output "cluster_instance_endpoints" {
  description = "Endpoints of the Aurora cluster instances keyed by instance suffix."
  value       = try({ for k, v in aws_rds_cluster_instance.this : k => v.endpoint }, {})
}
