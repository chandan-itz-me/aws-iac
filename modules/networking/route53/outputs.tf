output "zone_id" {
  description = "ID of the hosted zone the records are managed in."
  value       = local.zone_id
}

output "zone_arn" {
  description = "ARN of the hosted zone, if it was created by this module."
  value       = try(aws_route53_zone.this[0].arn, null)
}

output "zone_name" {
  description = "Domain name of the hosted zone, if it was created by this module."
  value       = try(aws_route53_zone.this[0].name, null)
}

output "name_servers" {
  description = "Name servers of the hosted zone, if it was created by this module."
  value       = try(aws_route53_zone.this[0].name_servers, [])
}

output "record_fqdns" {
  description = "Map of record key to the fully qualified domain name of the record."
  value       = { for k, r in aws_route53_record.this : k => r.fqdn }
}

output "record_names" {
  description = "Map of record key to the record name as stored in Route 53."
  value       = { for k, r in aws_route53_record.this : k => r.name }
}

output "health_check_ids" {
  description = "Map of health check key to health check ID."
  value       = { for k, h in aws_route53_health_check.this : k => h.id }
}
