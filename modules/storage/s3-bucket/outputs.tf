output "id" {
  description = "Name of the bucket."
  value       = aws_s3_bucket.this.id
}

output "arn" {
  description = "ARN of the bucket."
  value       = aws_s3_bucket.this.arn
}

output "bucket_domain_name" {
  description = "Global domain name of the bucket."
  value       = aws_s3_bucket.this.bucket_domain_name
}

output "regional_domain_name" {
  description = "Region-specific domain name of the bucket."
  value       = aws_s3_bucket.this.bucket_regional_domain_name
}

output "hosted_zone_id" {
  description = "Route 53 hosted zone ID of the region the bucket resides in."
  value       = aws_s3_bucket.this.hosted_zone_id
}

output "region" {
  description = "Region the bucket resides in."
  value       = aws_s3_bucket.this.region
}

output "website_endpoint" {
  description = "Website endpoint of the bucket, if website hosting is configured."
  value       = try(aws_s3_bucket_website_configuration.this[0].website_endpoint, null)
}
