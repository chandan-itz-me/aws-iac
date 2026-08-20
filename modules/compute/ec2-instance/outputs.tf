output "instance_ids" {
  description = "Map of instance name to instance ID."
  value       = { for k, v in aws_instance.this : k => v.id }
}

output "instance_arns" {
  description = "Map of instance name to instance ARN."
  value       = { for k, v in aws_instance.this : k => v.arn }
}

output "private_ips" {
  description = "Map of instance name to private IPv4 address."
  value       = { for k, v in aws_instance.this : k => v.private_ip }
}

output "public_ips" {
  description = "Map of instance name to public IPv4 address, if one was assigned."
  value       = { for k, v in aws_instance.this : k => v.public_ip }
}

output "elastic_ips" {
  description = "Map of instance name to associated Elastic IP address, if enabled."
  value       = { for k, v in aws_eip.this : k => v.public_ip }
}

output "primary_network_interface_ids" {
  description = "Map of instance name to primary network interface ID."
  value       = { for k, v in aws_instance.this : k => v.primary_network_interface_id }
}

output "availability_zones" {
  description = "Map of instance name to the availability zone it launched in."
  value       = { for k, v in aws_instance.this : k => v.availability_zone }
}

output "ami_id" {
  description = "AMI ID used to launch the instances."
  value       = local.ami_id
}

output "iam_instance_profile_name" {
  description = "Name of the instance profile created by this module, if any."
  value       = try(aws_iam_instance_profile.this[0].name, null)
}

output "iam_instance_profile_arn" {
  description = "ARN of the instance profile created by this module, if any."
  value       = try(aws_iam_instance_profile.this[0].arn, null)
}

output "additional_ebs_volume_ids" {
  description = "Map of standalone EBS volume key to volume ID."
  value       = { for k, v in aws_ebs_volume.this : k => v.id }
}
