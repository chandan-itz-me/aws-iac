output "arn" {
  description = "ARN of the load balancer."
  value       = aws_lb.this.arn
}

output "id" {
  description = "ID of the load balancer."
  value       = aws_lb.this.id
}

output "arn_suffix" {
  description = "ARN suffix of the load balancer, for use in CloudWatch metric dimensions."
  value       = aws_lb.this.arn_suffix
}

output "dns_name" {
  description = "DNS name of the load balancer."
  value       = aws_lb.this.dns_name
}

output "zone_id" {
  description = "Route53 hosted zone ID of the load balancer, for alias records."
  value       = aws_lb.this.zone_id
}

output "security_group_ids" {
  description = "Security groups attached to the load balancer."
  value       = aws_lb.this.security_groups
}

output "target_group_arns" {
  description = "Map of target group key to target group ARN."
  value       = { for k, tg in aws_lb_target_group.this : k => tg.arn }
}

output "target_group_arn_suffixes" {
  description = "Map of target group key to ARN suffix, for use in CloudWatch metric dimensions."
  value       = { for k, tg in aws_lb_target_group.this : k => tg.arn_suffix }
}

output "target_group_names" {
  description = "Map of target group key to target group name."
  value       = { for k, tg in aws_lb_target_group.this : k => tg.name }
}

output "listener_arns" {
  description = "Map of listener key to listener ARN."
  value       = { for k, l in aws_lb_listener.this : k => l.arn }
}

output "listener_rule_arns" {
  description = "Map of listener rule key to rule ARN."
  value       = { for k, r in aws_lb_listener_rule.this : k => r.arn }
}
