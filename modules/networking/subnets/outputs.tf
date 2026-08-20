output "public_subnets" {
  description = "Map of public subnet name to subnet ID."
  value       = { for k, s in aws_subnet.public : k => s.id }
}

output "public_subnet_ids" {
  description = "List of public subnet IDs ordered by subnet name."
  value       = [for k in sort(keys(var.public_subnets)) : aws_subnet.public[k].id]
}

output "public_subnet_arns" {
  description = "List of public subnet ARNs ordered by subnet name."
  value       = [for k in sort(keys(var.public_subnets)) : aws_subnet.public[k].arn]
}

output "public_subnet_cidr_blocks" {
  description = "List of public subnet CIDR blocks ordered by subnet name."
  value       = [for k in sort(keys(var.public_subnets)) : aws_subnet.public[k].cidr_block]
}

output "private_subnets" {
  description = "Map of private subnet name to subnet ID."
  value       = { for k, s in aws_subnet.private : k => s.id }
}

output "private_subnet_ids" {
  description = "List of private subnet IDs ordered by subnet name."
  value       = [for k in sort(keys(var.private_subnets)) : aws_subnet.private[k].id]
}

output "private_subnet_arns" {
  description = "List of private subnet ARNs ordered by subnet name."
  value       = [for k in sort(keys(var.private_subnets)) : aws_subnet.private[k].arn]
}

output "private_subnet_cidr_blocks" {
  description = "List of private subnet CIDR blocks ordered by subnet name."
  value       = [for k in sort(keys(var.private_subnets)) : aws_subnet.private[k].cidr_block]
}

output "database_subnets" {
  description = "Map of database subnet name to subnet ID."
  value       = { for k, s in aws_subnet.database : k => s.id }
}

output "database_subnet_ids" {
  description = "List of database subnet IDs ordered by subnet name."
  value       = [for k in sort(keys(var.database_subnets)) : aws_subnet.database[k].id]
}

output "database_subnet_arns" {
  description = "List of database subnet ARNs ordered by subnet name."
  value       = [for k in sort(keys(var.database_subnets)) : aws_subnet.database[k].arn]
}

output "database_subnet_cidr_blocks" {
  description = "List of database subnet CIDR blocks ordered by subnet name."
  value       = [for k in sort(keys(var.database_subnets)) : aws_subnet.database[k].cidr_block]
}

output "intra_subnets" {
  description = "Map of intra subnet name to subnet ID."
  value       = { for k, s in aws_subnet.intra : k => s.id }
}

output "intra_subnet_ids" {
  description = "List of intra subnet IDs ordered by subnet name."
  value       = [for k in sort(keys(var.intra_subnets)) : aws_subnet.intra[k].id]
}

output "intra_subnet_arns" {
  description = "List of intra subnet ARNs ordered by subnet name."
  value       = [for k in sort(keys(var.intra_subnets)) : aws_subnet.intra[k].arn]
}

output "intra_subnet_cidr_blocks" {
  description = "List of intra subnet CIDR blocks ordered by subnet name."
  value       = [for k in sort(keys(var.intra_subnets)) : aws_subnet.intra[k].cidr_block]
}

output "public_route_table_id" {
  description = "ID of the public route table, if any public subnets were created."
  value       = try(aws_route_table.public[0].id, null)
}

output "private_route_table_ids" {
  description = "Map of private route table key (availability zone, or 'shared') to route table ID."
  value       = { for k, rt in aws_route_table.private : k => rt.id }
}

output "database_route_table_id" {
  description = "ID of the database route table, if any database subnets were created."
  value       = try(aws_route_table.database[0].id, null)
}

output "intra_route_table_id" {
  description = "ID of the intra route table, if any intra subnets were created."
  value       = try(aws_route_table.intra[0].id, null)
}

output "database_subnet_group_name" {
  description = "Name of the RDS DB subnet group, if created."
  value       = try(aws_db_subnet_group.this[0].name, null)
}

output "database_subnet_group_arn" {
  description = "ARN of the RDS DB subnet group, if created."
  value       = try(aws_db_subnet_group.this[0].arn, null)
}

output "elasticache_subnet_group_name" {
  description = "Name of the ElastiCache subnet group, if created."
  value       = try(aws_elasticache_subnet_group.this[0].name, null)
}
