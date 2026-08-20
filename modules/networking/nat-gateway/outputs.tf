output "nat_gateway_ids" {
  description = "Map of subnet key to the NAT gateway ID created for it."
  value       = { for k, ngw in aws_nat_gateway.this : k => ngw.id }
}

output "nat_gateway_ids_by_az" {
  description = "Map of availability zone to NAT gateway ID, suitable for the nat_gateway_ids input of the subnets module."
  value       = local.nat_gateway_ids_by_az
}

output "nat_gateway_public_ips" {
  description = "Map of subnet key to the public IP of the NAT gateway. Empty for private connectivity."
  value       = { for k, ngw in aws_nat_gateway.this : k => ngw.public_ip }
}

output "nat_gateway_private_ips" {
  description = "Map of subnet key to the private IP of the NAT gateway."
  value       = { for k, ngw in aws_nat_gateway.this : k => ngw.private_ip }
}

output "nat_gateway_network_interface_ids" {
  description = "Map of subnet key to the elastic network interface backing the NAT gateway."
  value       = { for k, ngw in aws_nat_gateway.this : k => ngw.network_interface_id }
}

output "allocation_ids" {
  description = "Map of subnet key to the Elastic IP allocation ID used by the NAT gateway."
  value       = { for k, ngw in aws_nat_gateway.this : k => ngw.allocation_id }
}

output "created_eip_public_ips" {
  description = "Map of subnet key to the public IP of the Elastic IPs allocated by this module."
  value       = { for k, eip in aws_eip.this : k => eip.public_ip }
}
