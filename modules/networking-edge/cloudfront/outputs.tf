output "id" {
  description = "ID of the CloudFront distribution."
  value       = aws_cloudfront_distribution.this.id
}

output "arn" {
  description = "ARN of the CloudFront distribution."
  value       = aws_cloudfront_distribution.this.arn
}

output "domain_name" {
  description = "Domain name assigned to the distribution."
  value       = aws_cloudfront_distribution.this.domain_name
}

output "hosted_zone_id" {
  description = "Route53 hosted zone ID of the distribution, for alias records."
  value       = aws_cloudfront_distribution.this.hosted_zone_id
}

output "etag" {
  description = "Current version identifier of the distribution."
  value       = aws_cloudfront_distribution.this.etag
}

output "status" {
  description = "Current status of the distribution."
  value       = aws_cloudfront_distribution.this.status
}

output "origin_access_control_id" {
  description = "ID of the origin access control, if created."
  value       = try(aws_cloudfront_origin_access_control.this[0].id, null)
}

output "cache_policy_id" {
  description = "ID of the cache policy, if created."
  value       = try(aws_cloudfront_cache_policy.this[0].id, null)
}

output "response_headers_policy_id" {
  description = "ID of the response headers policy, if created."
  value       = try(aws_cloudfront_response_headers_policy.this[0].id, null)
}
