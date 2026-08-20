output "role_arn" {
  description = "ARN of the IAM role."
  value       = aws_iam_role.this.arn
}

output "role_name" {
  description = "Name of the IAM role."
  value       = aws_iam_role.this.name
}

output "role_id" {
  description = "ID of the IAM role."
  value       = aws_iam_role.this.id
}

output "role_unique_id" {
  description = "Stable and unique string identifying the IAM role."
  value       = aws_iam_role.this.unique_id
}

output "instance_profile_arn" {
  description = "ARN of the instance profile, if created."
  value       = try(aws_iam_instance_profile.this[0].arn, null)
}

output "instance_profile_name" {
  description = "Name of the instance profile, if created."
  value       = try(aws_iam_instance_profile.this[0].name, null)
}

output "instance_profile_id" {
  description = "ID of the instance profile, if created."
  value       = try(aws_iam_instance_profile.this[0].id, null)
}

output "assume_role_policy" {
  description = "Trust policy attached to the role as a JSON string."
  value       = aws_iam_role.this.assume_role_policy
}
