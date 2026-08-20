output "arn" {
  description = "ARN of the secret."
  value       = aws_secretsmanager_secret.this.arn
}

output "id" {
  description = "ID of the secret."
  value       = aws_secretsmanager_secret.this.id
}

output "name" {
  description = "Name of the secret."
  value       = aws_secretsmanager_secret.this.name
}

output "version_id" {
  description = "ID of the secret version created by this module, if any."
  value       = try(aws_secretsmanager_secret_version.this[0].version_id, aws_secretsmanager_secret_version.ignore_changes[0].version_id, null)
}

output "generated_secret_string" {
  description = "Generated secret value, if generate_secret_string is enabled."
  value       = try(random_password.this[0].result, null)
  sensitive   = true
}

output "replica_regions" {
  description = "Regions the secret is replicated to."
  value       = [for replica in aws_secretsmanager_secret.this.replica : replica.region]
}

output "rotation_enabled" {
  description = "Whether automatic rotation is configured for the secret."
  value       = try(aws_secretsmanager_secret_rotation.this[0].rotation_enabled, false)
}
