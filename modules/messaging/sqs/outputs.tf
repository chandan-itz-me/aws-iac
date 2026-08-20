output "queue_id" {
  description = "ID of the queue, which is also its URL."
  value       = aws_sqs_queue.this.id
}

output "queue_url" {
  description = "URL of the queue."
  value       = aws_sqs_queue.this.url
}

output "queue_arn" {
  description = "ARN of the queue."
  value       = aws_sqs_queue.this.arn
}

output "queue_name" {
  description = "Name of the queue, including the FIFO suffix when applicable."
  value       = aws_sqs_queue.this.name
}

output "dead_letter_queue_id" {
  description = "ID of the dead letter queue, if created."
  value       = try(aws_sqs_queue.dlq[0].id, null)
}

output "dead_letter_queue_url" {
  description = "URL of the dead letter queue, if created."
  value       = try(aws_sqs_queue.dlq[0].url, null)
}

output "dead_letter_queue_arn" {
  description = "ARN of the dead letter queue, if created."
  value       = try(aws_sqs_queue.dlq[0].arn, null)
}

output "dead_letter_queue_name" {
  description = "Name of the dead letter queue, if created."
  value       = try(aws_sqs_queue.dlq[0].name, null)
}
