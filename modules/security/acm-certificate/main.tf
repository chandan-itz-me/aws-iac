locals {
  create_requested_certificate = var.create_certificate && !var.import_certificate

  distinct_domain_names = distinct([
    for domain in compact(concat([var.domain_name], var.subject_alternative_names)) : replace(domain, "*.", "")
  ])

  create_dns_validation = local.create_requested_certificate && var.validate_certificate && var.validation_method == "DNS"

  validation_records = local.create_dns_validation ? {
    for domain in local.distinct_domain_names : domain => one([
      for option in aws_acm_certificate.this[0].domain_validation_options : {
        name   = option.resource_record_name
        record = option.resource_record_value
        type   = option.resource_record_type
      } if replace(option.domain_name, "*.", "") == domain
    ])
  } : {}

  certificate_arn = local.create_requested_certificate ? try(aws_acm_certificate.this[0].arn, null) : try(aws_acm_certificate.imported[0].arn, null)
}

resource "aws_acm_certificate" "this" {
  count = local.create_requested_certificate ? 1 : 0

  domain_name               = var.domain_name
  subject_alternative_names = var.subject_alternative_names
  validation_method         = var.validation_method
  key_algorithm             = var.key_algorithm

  dynamic "validation_option" {
    for_each = var.validation_method == "EMAIL" ? var.validation_options : []

    content {
      domain_name       = validation_option.value.domain_name
      validation_domain = validation_option.value.validation_domain
    }
  }

  tags = merge(var.tags, { Name = var.name })

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_acm_certificate" "imported" {
  count = var.import_certificate ? 1 : 0

  private_key       = var.private_key
  certificate_body  = var.certificate_body
  certificate_chain = var.certificate_chain

  tags = merge(var.tags, { Name = var.name })

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_route53_record" "validation" {
  for_each = local.validation_records

  zone_id         = try(var.zone_ids[each.key], var.zone_id)
  name            = each.value.name
  type            = each.value.type
  records         = [each.value.record]
  ttl             = var.validation_record_ttl
  allow_overwrite = var.validation_record_allow_overwrite
}

resource "aws_acm_certificate_validation" "this" {
  count = local.create_dns_validation ? 1 : 0

  certificate_arn         = aws_acm_certificate.this[0].arn
  validation_record_fqdns = [for record in aws_route53_record.validation : record.fqdn]
}
