output "primary_endpoint_address" {
  description = "Address of the primary node in a non-clustered replication group."
  value       = try(aws_elasticache_replication_group.this[0].primary_endpoint_address, null)
}

output "reader_endpoint_address" {
  description = "Reader endpoint address of a non-clustered replication group."
  value       = try(aws_elasticache_replication_group.this[0].reader_endpoint_address, null)
}

output "configuration_endpoint_address" {
  description = "Configuration endpoint of a cluster mode replication group or a Memcached cluster."
  value       = try(aws_elasticache_replication_group.this[0].configuration_endpoint_address, aws_elasticache_cluster.this[0].configuration_endpoint, null)
}

output "port" {
  description = "Port the cache listens on."
  value       = try(aws_elasticache_replication_group.this[0].port, aws_elasticache_cluster.this[0].port, null)
}

output "arn" {
  description = "ARN of the replication group or cache cluster."
  value       = try(aws_elasticache_replication_group.this[0].arn, aws_elasticache_cluster.this[0].arn, null)
}

output "id" {
  description = "ID of the replication group or cache cluster."
  value       = try(aws_elasticache_replication_group.this[0].id, aws_elasticache_cluster.this[0].id, null)
}

output "member_clusters" {
  description = "Identifiers of the cache clusters that make up the replication group."
  value       = try(aws_elasticache_replication_group.this[0].member_clusters, [])
}

output "cache_nodes" {
  description = "Nodes of the Memcached cluster, including their address, port and availability zone."
  value       = try(aws_elasticache_cluster.this[0].cache_nodes, [])
}

output "subnet_group_name" {
  description = "Name of the cache subnet group used by the cache."
  value       = local.subnet_group_name
}

output "parameter_group_name" {
  description = "Name of the cache parameter group used by the cache."
  value       = local.parameter_group
}

output "engine_version_actual" {
  description = "Engine version actually running on the cache."
  value       = try(aws_elasticache_replication_group.this[0].engine_version_actual, aws_elasticache_cluster.this[0].engine_version_actual, null)
}
