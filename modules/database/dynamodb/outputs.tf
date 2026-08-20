output "id" {
  description = "ID of the DynamoDB table."
  value       = try(aws_dynamodb_table.this[0].id, aws_dynamodb_table.autoscaled[0].id, null)
}

output "name" {
  description = "Name of the DynamoDB table."
  value       = try(aws_dynamodb_table.this[0].name, aws_dynamodb_table.autoscaled[0].name, null)
}

output "arn" {
  description = "ARN of the DynamoDB table."
  value       = try(aws_dynamodb_table.this[0].arn, aws_dynamodb_table.autoscaled[0].arn, null)
}

output "stream_arn" {
  description = "ARN of the table stream, if streams are enabled."
  value       = try(aws_dynamodb_table.this[0].stream_arn, aws_dynamodb_table.autoscaled[0].stream_arn, null)
}

output "stream_label" {
  description = "Timestamp label of the table stream, if streams are enabled."
  value       = try(aws_dynamodb_table.this[0].stream_label, aws_dynamodb_table.autoscaled[0].stream_label, null)
}
