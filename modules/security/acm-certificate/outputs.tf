output "arn" {
  description = "ARN of the certificate."
  value       = local.certificate_arn
}

output "id" {
  description = "ID of the certificate."
  value       = try(aws_acm_certificate.this[0].id, aws_acm_certificate.imported[0].id, null)
}

output "domain_name" {
  description = "Domain name the certificate is issued for."
  value       = try(aws_acm_certificate.this[0].domain_name, aws_acm_certificate.imported[0].domain_name, null)
}

output "status" {
  description = "Status of the certificate."
  value       = try(aws_acm_certificate.this[0].status, aws_acm_certificate.imported[0].status, null)
}

output "domain_validation_options" {
  description = "Domain validation options returned by ACM for the requested certificate."
  value       = try(aws_acm_certificate.this[0].domain_validation_options, null)
}

output "validation_record_fqdns" {
  description = "FQDNs of the Route53 validation records created by this module."
  value       = [for record in aws_route53_record.validation : record.fqdn]
}

output "not_after" {
  description = "Expiry timestamp of the certificate."
  value       = try(aws_acm_certificate.this[0].not_after, aws_acm_certificate.imported[0].not_after, null)
}
