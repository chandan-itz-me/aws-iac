output "id" {
  description = "ID of the VPC peering connection."
  value       = aws_vpc_peering_connection.this.id
}

output "accept_status" {
  description = "Accept status of the peering connection as seen from the requester."
  value       = aws_vpc_peering_connection.this.accept_status
}

output "accepter_accept_status" {
  description = "Accept status reported by the accepter resource, if it is managed by this module."
  value       = try(aws_vpc_peering_connection_accepter.this[0].accept_status, null)
}

output "requester_vpc_id" {
  description = "ID of the requester VPC."
  value       = aws_vpc_peering_connection.this.vpc_id
}

output "peer_vpc_id" {
  description = "ID of the accepter VPC."
  value       = aws_vpc_peering_connection.this.peer_vpc_id
}

output "route_ids" {
  description = "Map of route key to the route resource ID created for the peering connection."
  value       = { for k, r in aws_route.this : k => r.id }
}
