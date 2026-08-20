output "gateway_endpoint_ids" {
  description = "Map of gateway endpoint key to endpoint ID."
  value       = { for k, e in aws_vpc_endpoint.gateway : k => e.id }
}

output "gateway_endpoint_arns" {
  description = "Map of gateway endpoint key to endpoint ARN."
  value       = { for k, e in aws_vpc_endpoint.gateway : k => e.arn }
}

output "gateway_endpoint_prefix_list_ids" {
  description = "Map of gateway endpoint key to the managed prefix list ID of the service."
  value       = { for k, e in aws_vpc_endpoint.gateway : k => e.prefix_list_id }
}

output "interface_endpoint_ids" {
  description = "Map of interface endpoint key to endpoint ID."
  value       = { for k, e in aws_vpc_endpoint.interface : k => e.id }
}

output "interface_endpoint_arns" {
  description = "Map of interface endpoint key to endpoint ARN."
  value       = { for k, e in aws_vpc_endpoint.interface : k => e.arn }
}

output "interface_endpoint_dns_entries" {
  description = "Map of interface endpoint key to the list of DNS entries exposed by the endpoint."
  value       = { for k, e in aws_vpc_endpoint.interface : k => e.dns_entry }
}

output "interface_endpoint_network_interface_ids" {
  description = "Map of interface endpoint key to the elastic network interfaces backing the endpoint."
  value       = { for k, e in aws_vpc_endpoint.interface : k => e.network_interface_ids }
}
