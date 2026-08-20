output "vpc_id" {
  description = "ID of the VPC."
  value       = aws_vpc.this.id
}

output "vpc_arn" {
  description = "ARN of the VPC."
  value       = aws_vpc.this.arn
}

output "cidr_block" {
  description = "Primary IPv4 CIDR block of the VPC."
  value       = aws_vpc.this.cidr_block
}

output "secondary_cidr_blocks" {
  description = "Secondary IPv4 CIDR blocks associated with the VPC."
  value       = [for a in aws_vpc_ipv4_cidr_block_association.secondary : a.cidr_block]
}

output "ipv6_cidr_block" {
  description = "IPv6 CIDR block of the VPC, if requested."
  value       = aws_vpc.this.ipv6_cidr_block
}

output "default_security_group_id" {
  description = "ID of the VPC default security group."
  value       = aws_vpc.this.default_security_group_id
}

output "default_route_table_id" {
  description = "ID of the VPC default route table."
  value       = aws_vpc.this.default_route_table_id
}

output "main_route_table_id" {
  description = "ID of the main route table associated with the VPC."
  value       = aws_vpc.this.main_route_table_id
}

output "internet_gateway_id" {
  description = "ID of the internet gateway, if created."
  value       = try(aws_internet_gateway.this[0].id, null)
}

output "flow_log_id" {
  description = "ID of the VPC flow log, if enabled."
  value       = try(aws_flow_log.this[0].id, null)
}
