output "id" {
  description = "ID of the EFS file system."
  value       = aws_efs_file_system.this.id
}

output "arn" {
  description = "ARN of the EFS file system."
  value       = aws_efs_file_system.this.arn
}

output "dns_name" {
  description = "DNS name of the EFS file system."
  value       = aws_efs_file_system.this.dns_name
}

output "mount_target_ids" {
  description = "Map of mount target keys to mount target IDs."
  value       = { for k, m in aws_efs_mount_target.this : k => m.id }
}

output "mount_target_ip_addresses" {
  description = "Map of mount target keys to the IP address of the mount target."
  value       = { for k, m in aws_efs_mount_target.this : k => m.ip_address }
}

output "mount_target_network_interface_ids" {
  description = "Map of mount target keys to the network interface backing the mount target."
  value       = { for k, m in aws_efs_mount_target.this : k => m.network_interface_id }
}

output "access_point_ids" {
  description = "Map of access point names to access point IDs."
  value       = { for k, a in aws_efs_access_point.this : k => a.id }
}

output "access_point_arns" {
  description = "Map of access point names to access point ARNs."
  value       = { for k, a in aws_efs_access_point.this : k => a.arn }
}

output "security_group_id" {
  description = "ID of the module-created security group, if created."
  value       = try(aws_security_group.this[0].id, null)
}
