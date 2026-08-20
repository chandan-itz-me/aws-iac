output "topic_arn" {
  description = "ARN of the SNS topic."
  value       = aws_sns_topic.this.arn
}

output "topic_id" {
  description = "ID of the SNS topic."
  value       = aws_sns_topic.this.id
}

output "topic_name" {
  description = "Name of the SNS topic, including the FIFO suffix when applicable."
  value       = aws_sns_topic.this.name
}

output "topic_owner" {
  description = "AWS account ID that owns the topic."
  value       = aws_sns_topic.this.owner
}

output "subscription_arns" {
  description = "Map of subscription key to subscription ARN."
  value       = { for k, s in aws_sns_topic_subscription.this : k => s.arn }
}

output "topic_policy" {
  description = "JSON policy attached to the topic, if one was created."
  value       = try(data.aws_iam_policy_document.topic[0].json, null)
}
