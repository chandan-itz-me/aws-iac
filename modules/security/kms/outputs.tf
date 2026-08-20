output "key_id" {
  description = "ID of the KMS key."
  value       = local.key_id
}

output "key_arn" {
  description = "ARN of the KMS key."
  value       = local.key_arn
}

output "alias_names" {
  description = "Names of the aliases pointing at the key."
  value       = [for alias in aws_kms_alias.this : alias.name]
}

output "alias_arns" {
  description = "ARNs of the aliases pointing at the key."
  value       = [for alias in aws_kms_alias.this : alias.arn]
}

output "key_policy" {
  description = "Key policy attached to the key as a JSON string."
  value       = data.aws_iam_policy_document.this.json
}

output "grant_ids" {
  description = "Grant ids of the created grants, keyed by grant name."
  value       = { for name, grant in aws_kms_grant.this : name => grant.grant_id }
}
