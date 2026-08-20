locals {
  zone_id = var.create_zone ? aws_route53_zone.this[0].zone_id : var.zone_id
}

resource "aws_route53_zone" "this" {
  count = var.create_zone ? 1 : 0

  name          = var.name
  comment       = var.comment
  force_destroy = var.force_destroy

  dynamic "vpc" {
    for_each = var.vpc_associations

    content {
      vpc_id     = vpc.value.vpc_id
      vpc_region = vpc.value.vpc_region
    }
  }

  tags = merge(var.tags, { Name = var.name })
}

resource "aws_route53_health_check" "this" {
  for_each = var.health_checks

  type               = each.value.type
  fqdn               = each.value.fqdn
  ip_address         = each.value.ip_address
  port               = each.value.port
  resource_path      = each.value.resource_path
  search_string      = each.value.search_string
  failure_threshold  = each.value.failure_threshold
  request_interval   = each.value.request_interval
  measure_latency    = each.value.measure_latency
  invert_healthcheck = each.value.invert_healthcheck
  enable_sni         = each.value.enable_sni

  tags = merge(var.tags, each.value.tags, { Name = "${var.name}-${each.key}" })
}

resource "aws_route53_record" "this" {
  for_each = var.records

  zone_id         = local.zone_id
  name            = each.value.name
  type            = each.value.type
  ttl             = each.value.alias == null ? each.value.ttl : null
  records         = each.value.alias == null ? each.value.records : null
  set_identifier  = each.value.set_identifier
  health_check_id = each.value.health_check_id != null ? each.value.health_check_id : try(aws_route53_health_check.this[each.value.health_check_key].id, null)
  allow_overwrite = each.value.allow_overwrite

  multivalue_answer_routing_policy = each.value.multivalue_answer_routing_policy

  dynamic "alias" {
    for_each = each.value.alias == null ? [] : [each.value.alias]

    content {
      name                   = alias.value.name
      zone_id                = alias.value.zone_id
      evaluate_target_health = alias.value.evaluate_target_health
    }
  }

  dynamic "weighted_routing_policy" {
    for_each = each.value.weighted_routing_policy == null ? [] : [each.value.weighted_routing_policy]

    content {
      weight = weighted_routing_policy.value.weight
    }
  }

  dynamic "latency_routing_policy" {
    for_each = each.value.latency_routing_policy == null ? [] : [each.value.latency_routing_policy]

    content {
      region = latency_routing_policy.value.region
    }
  }

  dynamic "failover_routing_policy" {
    for_each = each.value.failover_routing_policy == null ? [] : [each.value.failover_routing_policy]

    content {
      type = failover_routing_policy.value.type
    }
  }

  dynamic "geolocation_routing_policy" {
    for_each = each.value.geolocation_routing_policy == null ? [] : [each.value.geolocation_routing_policy]

    content {
      continent   = geolocation_routing_policy.value.continent
      country     = geolocation_routing_policy.value.country
      subdivision = geolocation_routing_policy.value.subdivision
    }
  }
}
