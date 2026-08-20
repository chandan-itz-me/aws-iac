output "arn" {
  description = "ARN of the IAM policy."
  value       = aws_iam_policy.this.arn
}

output "id" {
  description = "ID of the IAM policy."
  value       = aws_iam_policy.this.id
}

output "name" {
  description = "Name of the IAM policy."
  value       = aws_iam_policy.this.name
}

output "policy" {
  description = "Policy document attached to the policy as a JSON string."
  value       = aws_iam_policy.this.policy
}

output "role_attachment_count" {
  description = "Number of roles the policy is attached to."
  value       = length(aws_iam_role_policy_attachment.this)
}

output "user_attachment_count" {
  description = "Number of users the policy is attached to."
  value       = length(aws_iam_user_policy_attachment.this)
}

output "group_attachment_count" {
  description = "Number of groups the policy is attached to."
  value       = length(aws_iam_group_policy_attachment.this)
}
