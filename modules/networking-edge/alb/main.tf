locals {
  is_application = var.load_balancer_type == "application"

  listener_default_actions = {
    for k, v in var.listeners : k => v.default_action
  }
}

resource "aws_lb" "this" {
  name                                                         = var.name
  internal                                                     = var.internal
  load_balancer_type                                           = var.load_balancer_type
  ip_address_type                                              = var.ip_address_type
  security_groups                                              = local.is_application ? var.security_group_ids : null
  subnets                                                      = length(var.subnet_mappings) > 0 ? null : var.subnet_ids
  enable_deletion_protection                                   = var.enable_deletion_protection
  enable_cross_zone_load_balancing                             = local.is_application ? null : var.enable_cross_zone_load_balancing
  idle_timeout                                                 = local.is_application ? var.idle_timeout : null
  drop_invalid_header_fields                                   = local.is_application ? var.drop_invalid_header_fields : null
  enable_http2                                                 = local.is_application ? var.enable_http2 : null
  preserve_host_header                                         = local.is_application ? var.preserve_host_header : null
  desync_mitigation_mode                                       = local.is_application ? var.desync_mitigation_mode : null
  enable_waf_fail_open                                         = local.is_application ? var.enable_waf_fail_open : null
  xff_header_processing_mode                                   = local.is_application ? var.xff_header_processing_mode : null
  enforce_security_group_inbound_rules_on_private_link_traffic = local.is_application ? null : var.enforce_security_group_inbound_rules_on_private_link_traffic

  dynamic "subnet_mapping" {
    for_each = var.subnet_mappings

    content {
      subnet_id            = subnet_mapping.value.subnet_id
      allocation_id        = subnet_mapping.value.allocation_id
      private_ipv4_address = subnet_mapping.value.private_ipv4_address
      ipv6_address         = subnet_mapping.value.ipv6_address
    }
  }

  dynamic "access_logs" {
    for_each = var.access_logs == null ? [] : [var.access_logs]

    content {
      bucket  = access_logs.value.bucket
      prefix  = access_logs.value.prefix
      enabled = access_logs.value.enabled
    }
  }

  dynamic "connection_logs" {
    for_each = local.is_application && var.connection_logs != null ? [var.connection_logs] : []

    content {
      bucket  = connection_logs.value.bucket
      prefix  = connection_logs.value.prefix
      enabled = connection_logs.value.enabled
    }
  }

  tags = merge(var.tags, { Name = var.name })
}

resource "aws_lb_target_group" "this" {
  for_each = var.target_groups

  name                              = coalesce(each.value.name, "${var.name}-${each.key}")
  port                              = each.value.port
  protocol                          = each.value.protocol
  protocol_version                  = each.value.protocol_version
  target_type                       = each.value.target_type
  vpc_id                            = coalesce(each.value.vpc_id, var.vpc_id)
  deregistration_delay              = each.value.deregistration_delay
  slow_start                        = each.value.slow_start
  load_balancing_algorithm_type     = each.value.load_balancing_algorithm_type
  load_balancing_cross_zone_enabled = each.value.load_balancing_cross_zone_enabled
  preserve_client_ip                = each.value.preserve_client_ip
  proxy_protocol_v2                 = each.value.proxy_protocol_v2
  connection_termination            = each.value.connection_termination
  ip_address_type                   = each.value.ip_address_type

  dynamic "health_check" {
    for_each = each.value.health_check == null ? [] : [each.value.health_check]

    content {
      enabled             = health_check.value.enabled
      healthy_threshold   = health_check.value.healthy_threshold
      unhealthy_threshold = health_check.value.unhealthy_threshold
      interval            = health_check.value.interval
      matcher             = health_check.value.matcher
      path                = health_check.value.path
      port                = health_check.value.port
      protocol            = health_check.value.protocol
      timeout             = health_check.value.timeout
    }
  }

  dynamic "stickiness" {
    for_each = each.value.stickiness == null ? [] : [each.value.stickiness]

    content {
      enabled         = stickiness.value.enabled
      type            = stickiness.value.type
      cookie_duration = stickiness.value.cookie_duration
      cookie_name     = stickiness.value.cookie_name
    }
  }

  tags = merge(var.tags, { Name = coalesce(each.value.name, "${var.name}-${each.key}") })

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_lb_target_group_attachment" "this" {
  for_each = var.target_group_attachments

  target_group_arn  = aws_lb_target_group.this[each.value.target_group_key].arn
  target_id         = each.value.target_id
  port              = each.value.port
  availability_zone = each.value.availability_zone
}

resource "aws_lb_listener" "this" {
  for_each = var.listeners

  load_balancer_arn = aws_lb.this.arn
  port              = each.value.port
  protocol          = each.value.protocol
  ssl_policy        = contains(["HTTPS", "TLS"], each.value.protocol) ? coalesce(each.value.ssl_policy, var.default_ssl_policy) : null
  certificate_arn   = contains(["HTTPS", "TLS"], each.value.protocol) ? each.value.certificate_arn : null
  alpn_policy       = each.value.protocol == "TLS" ? each.value.alpn_policy : null

  dynamic "default_action" {
    for_each = each.value.default_action.authenticate_cognito == null ? [] : [each.value.default_action.authenticate_cognito]

    content {
      type  = "authenticate-cognito"
      order = 1

      authenticate_cognito {
        user_pool_arn                       = default_action.value.user_pool_arn
        user_pool_client_id                 = default_action.value.user_pool_client_id
        user_pool_domain                    = default_action.value.user_pool_domain
        session_cookie_name                 = default_action.value.session_cookie_name
        session_timeout                     = default_action.value.session_timeout
        scope                               = default_action.value.scope
        on_unauthenticated_request          = default_action.value.on_unauthenticated_request
        authentication_request_extra_params = default_action.value.authentication_request_extra_params
      }
    }
  }

  dynamic "default_action" {
    for_each = each.value.default_action.authenticate_oidc == null ? [] : [each.value.default_action.authenticate_oidc]

    content {
      type  = "authenticate-oidc"
      order = 1

      authenticate_oidc {
        issuer                              = default_action.value.issuer
        authorization_endpoint              = default_action.value.authorization_endpoint
        token_endpoint                      = default_action.value.token_endpoint
        user_info_endpoint                  = default_action.value.user_info_endpoint
        client_id                           = default_action.value.client_id
        client_secret                       = default_action.value.client_secret
        session_cookie_name                 = default_action.value.session_cookie_name
        session_timeout                     = default_action.value.session_timeout
        scope                               = default_action.value.scope
        on_unauthenticated_request          = default_action.value.on_unauthenticated_request
        authentication_request_extra_params = default_action.value.authentication_request_extra_params
      }
    }
  }

  default_action {
    type             = each.value.default_action.type
    order            = local.listener_default_actions[each.key].authenticate_cognito != null || local.listener_default_actions[each.key].authenticate_oidc != null ? 2 : null
    target_group_arn = each.value.default_action.type == "forward" && each.value.default_action.forward == null ? try(aws_lb_target_group.this[each.value.default_action.target_group_key].arn, each.value.default_action.target_group_arn) : null

    dynamic "forward" {
      for_each = each.value.default_action.forward == null ? [] : [each.value.default_action.forward]

      content {
        dynamic "target_group" {
          for_each = forward.value.target_groups

          content {
            arn    = try(aws_lb_target_group.this[target_group.value.target_group_key].arn, target_group.value.arn)
            weight = target_group.value.weight
          }
        }

        dynamic "stickiness" {
          for_each = forward.value.stickiness == null ? [] : [forward.value.stickiness]

          content {
            enabled  = stickiness.value.enabled
            duration = stickiness.value.duration
          }
        }
      }
    }

    dynamic "redirect" {
      for_each = each.value.default_action.redirect == null ? [] : [each.value.default_action.redirect]

      content {
        host        = redirect.value.host
        path        = redirect.value.path
        port        = redirect.value.port
        protocol    = redirect.value.protocol
        query       = redirect.value.query
        status_code = redirect.value.status_code
      }
    }

    dynamic "fixed_response" {
      for_each = each.value.default_action.fixed_response == null ? [] : [each.value.default_action.fixed_response]

      content {
        content_type = fixed_response.value.content_type
        message_body = fixed_response.value.message_body
        status_code  = fixed_response.value.status_code
      }
    }
  }

  tags = merge(var.tags, { Name = "${var.name}-${each.key}" })
}

resource "aws_lb_listener_certificate" "this" {
  for_each = var.listener_certificates

  listener_arn    = aws_lb_listener.this[each.value.listener_key].arn
  certificate_arn = each.value.certificate_arn
}

resource "aws_lb_listener_rule" "this" {
  for_each = var.listener_rules

  listener_arn = aws_lb_listener.this[each.value.listener_key].arn
  priority     = each.value.priority

  action {
    type             = each.value.action.type
    target_group_arn = each.value.action.type == "forward" && each.value.action.forward == null ? try(aws_lb_target_group.this[each.value.action.target_group_key].arn, each.value.action.target_group_arn) : null

    dynamic "forward" {
      for_each = each.value.action.forward == null ? [] : [each.value.action.forward]

      content {
        dynamic "target_group" {
          for_each = forward.value.target_groups

          content {
            arn    = try(aws_lb_target_group.this[target_group.value.target_group_key].arn, target_group.value.arn)
            weight = target_group.value.weight
          }
        }

        dynamic "stickiness" {
          for_each = forward.value.stickiness == null ? [] : [forward.value.stickiness]

          content {
            enabled  = stickiness.value.enabled
            duration = stickiness.value.duration
          }
        }
      }
    }

    dynamic "redirect" {
      for_each = each.value.action.redirect == null ? [] : [each.value.action.redirect]

      content {
        host        = redirect.value.host
        path        = redirect.value.path
        port        = redirect.value.port
        protocol    = redirect.value.protocol
        query       = redirect.value.query
        status_code = redirect.value.status_code
      }
    }

    dynamic "fixed_response" {
      for_each = each.value.action.fixed_response == null ? [] : [each.value.action.fixed_response]

      content {
        content_type = fixed_response.value.content_type
        message_body = fixed_response.value.message_body
        status_code  = fixed_response.value.status_code
      }
    }
  }

  dynamic "condition" {
    for_each = each.value.conditions

    content {
      dynamic "path_pattern" {
        for_each = condition.value.path_patterns == null ? [] : [condition.value.path_patterns]

        content {
          values = path_pattern.value
        }
      }

      dynamic "host_header" {
        for_each = condition.value.host_headers == null ? [] : [condition.value.host_headers]

        content {
          values = host_header.value
        }
      }

      dynamic "http_header" {
        for_each = condition.value.http_header == null ? [] : [condition.value.http_header]

        content {
          http_header_name = http_header.value.name
          values           = http_header.value.values
        }
      }

      dynamic "http_request_method" {
        for_each = condition.value.http_request_methods == null ? [] : [condition.value.http_request_methods]

        content {
          values = http_request_method.value
        }
      }

      dynamic "query_string" {
        for_each = condition.value.query_strings == null ? [] : condition.value.query_strings

        content {
          key   = query_string.value.key
          value = query_string.value.value
        }
      }

      dynamic "source_ip" {
        for_each = condition.value.source_ips == null ? [] : [condition.value.source_ips]

        content {
          values = source_ip.value
        }
      }
    }
  }

  tags = merge(var.tags, { Name = "${var.name}-${each.key}" })
}
