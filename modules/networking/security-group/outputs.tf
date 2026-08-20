output "security_group_id" {
  description = "ID of the security group."
  value       = local.security_group_id
}

output "security_group_arn" {
  description = "ARN of the security group."
  value       = local.security_group_arn
}

output "security_group_name" {
  description = "Resolved name of the security group, which is generated when use_name_prefix is true."
  value       = var.create_before_destroy ? aws_security_group.cbd[0].name : aws_security_group.this[0].name
}

output "security_group_vpc_id" {
  description = "ID of the VPC the security group belongs to."
  value       = var.create_before_destroy ? aws_security_group.cbd[0].vpc_id : aws_security_group.this[0].vpc_id
}

output "ingress_rule_ids" {
  description = "Map of ingress rule key to security group rule ID."
  value       = { for k, r in aws_vpc_security_group_ingress_rule.this : k => r.security_group_rule_id }
}

output "egress_rule_ids" {
  description = "Map of egress rule key to security group rule ID."
  value       = { for k, r in aws_vpc_security_group_egress_rule.this : k => r.security_group_rule_id }
}
