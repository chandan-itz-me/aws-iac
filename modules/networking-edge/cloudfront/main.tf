locals {
  origin_access_control_id = try(aws_cloudfront_origin_access_control.this[0].id, null)

  default_behavior = var.default_cache_behavior
}

resource "aws_cloudfront_origin_access_control" "this" {
  count = var.create_origin_access_control ? 1 : 0

  name                              = "${var.name}-oac"
  description                       = "Origin access control for ${var.name}."
  origin_access_control_origin_type = var.origin_access_control_origin_type
  signing_behavior                  = var.origin_access_control_signing_behavior
  signing_protocol                  = "sigv4"
}

resource "aws_cloudfront_cache_policy" "this" {
  count = var.create_cache_policy ? 1 : 0

  name        = "${var.name}-cache"
  comment     = "Cache policy for ${var.name}."
  min_ttl     = var.cache_policy.min_ttl
  default_ttl = var.cache_policy.default_ttl
  max_ttl     = var.cache_policy.max_ttl

  parameters_in_cache_key_and_forwarded_to_origin {
    enable_accept_encoding_brotli = var.cache_policy.enable_accept_encoding_brotli
    enable_accept_encoding_gzip   = var.cache_policy.enable_accept_encoding_gzip

    cookies_config {
      cookie_behavior = var.cache_policy.cookie_behavior

      dynamic "cookies" {
        for_each = length(var.cache_policy.cookies) > 0 ? [1] : []

        content {
          items = var.cache_policy.cookies
        }
      }
    }

    headers_config {
      header_behavior = var.cache_policy.header_behavior

      dynamic "headers" {
        for_each = length(var.cache_policy.headers) > 0 ? [1] : []

        content {
          items = var.cache_policy.headers
        }
      }
    }

    query_strings_config {
      query_string_behavior = var.cache_policy.query_string_behavior

      dynamic "query_strings" {
        for_each = length(var.cache_policy.query_strings) > 0 ? [1] : []

        content {
          items = var.cache_policy.query_strings
        }
      }
    }
  }
}

resource "aws_cloudfront_response_headers_policy" "this" {
  count = var.create_response_headers_policy ? 1 : 0

  name    = "${var.name}-response-headers"
  comment = "Response headers policy for ${var.name}."

  security_headers_config {
    content_type_options {
      override = true
    }

    frame_options {
      frame_option = var.response_headers_policy.frame_option
      override     = true
    }

    referrer_policy {
      referrer_policy = var.response_headers_policy.referrer_policy
      override        = true
    }

    strict_transport_security {
      access_control_max_age_sec = var.response_headers_policy.hsts_max_age_sec
      include_subdomains         = var.response_headers_policy.hsts_include_subdomains
      preload                    = var.response_headers_policy.hsts_preload
      override                   = true
    }

    xss_protection {
      protection = true
      mode_block = true
      override   = true
    }

    dynamic "content_security_policy" {
      for_each = var.response_headers_policy.content_security_policy == null ? [] : [var.response_headers_policy.content_security_policy]

      content {
        content_security_policy = content_security_policy.value
        override                = true
      }
    }
  }

  dynamic "custom_headers_config" {
    for_each = length(var.response_headers_policy.custom_headers) > 0 ? [1] : []

    content {
      dynamic "items" {
        for_each = var.response_headers_policy.custom_headers

        content {
          header   = items.value.header
          value    = items.value.value
          override = items.value.override
        }
      }
    }
  }
}

resource "aws_cloudfront_distribution" "this" {
  enabled             = var.enabled
  is_ipv6_enabled     = var.is_ipv6_enabled
  comment             = coalesce(var.comment, var.name)
  default_root_object = var.default_root_object
  aliases             = var.aliases
  price_class         = var.price_class
  web_acl_id          = var.web_acl_id
  http_version        = var.http_version
  retain_on_delete    = var.retain_on_delete
  wait_for_deployment = var.wait_for_deployment

  dynamic "origin" {
    for_each = var.origins

    content {
      origin_id                = origin.key
      domain_name              = origin.value.domain_name
      origin_path              = origin.value.origin_path
      connection_attempts      = origin.value.connection_attempts
      connection_timeout       = origin.value.connection_timeout
      origin_access_control_id = origin.value.use_module_origin_access_control ? local.origin_access_control_id : origin.value.origin_access_control_id

      dynamic "custom_header" {
        for_each = origin.value.custom_headers

        content {
          name  = custom_header.key
          value = custom_header.value
        }
      }

      dynamic "custom_origin_config" {
        for_each = origin.value.custom_origin_config == null ? [] : [origin.value.custom_origin_config]

        content {
          http_port                = custom_origin_config.value.http_port
          https_port               = custom_origin_config.value.https_port
          origin_protocol_policy   = custom_origin_config.value.origin_protocol_policy
          origin_ssl_protocols     = custom_origin_config.value.origin_ssl_protocols
          origin_keepalive_timeout = custom_origin_config.value.origin_keepalive_timeout
          origin_read_timeout      = custom_origin_config.value.origin_read_timeout
        }
      }

      dynamic "s3_origin_config" {
        for_each = origin.value.s3_origin_config == null ? [] : [origin.value.s3_origin_config]

        content {
          origin_access_identity = s3_origin_config.value.origin_access_identity
        }
      }

      dynamic "origin_shield" {
        for_each = origin.value.origin_shield == null ? [] : [origin.value.origin_shield]

        content {
          enabled              = origin_shield.value.enabled
          origin_shield_region = origin_shield.value.origin_shield_region
        }
      }
    }
  }

  dynamic "origin_group" {
    for_each = var.origin_groups

    content {
      origin_id = origin_group.key

      failover_criteria {
        status_codes = origin_group.value.failover_status_codes
      }

      member {
        origin_id = origin_group.value.primary_origin_key
      }

      member {
        origin_id = origin_group.value.secondary_origin_key
      }
    }
  }

  default_cache_behavior {
    target_origin_id           = local.default_behavior.target_origin_key
    allowed_methods            = local.default_behavior.allowed_methods
    cached_methods             = local.default_behavior.cached_methods
    compress                   = local.default_behavior.compress
    viewer_protocol_policy     = local.default_behavior.viewer_protocol_policy
    cache_policy_id            = local.default_behavior.cache_policy_id
    origin_request_policy_id   = local.default_behavior.origin_request_policy_id
    response_headers_policy_id = local.default_behavior.response_headers_policy_id
    realtime_log_config_arn    = local.default_behavior.realtime_log_config_arn
    field_level_encryption_id  = local.default_behavior.field_level_encryption_id
    smooth_streaming           = local.default_behavior.smooth_streaming
    trusted_key_groups         = local.default_behavior.trusted_key_groups
    trusted_signers            = local.default_behavior.trusted_signers
    min_ttl                    = local.default_behavior.cache_policy_id == null ? local.default_behavior.min_ttl : null
    default_ttl                = local.default_behavior.cache_policy_id == null ? local.default_behavior.default_ttl : null
    max_ttl                    = local.default_behavior.cache_policy_id == null ? local.default_behavior.max_ttl : null

    dynamic "forwarded_values" {
      for_each = local.default_behavior.cache_policy_id == null && local.default_behavior.forwarded_values != null ? [local.default_behavior.forwarded_values] : []

      content {
        query_string            = forwarded_values.value.query_string
        query_string_cache_keys = forwarded_values.value.query_string_cache_keys
        headers                 = forwarded_values.value.headers

        cookies {
          forward           = forwarded_values.value.cookies_forward
          whitelisted_names = forwarded_values.value.cookies_whitelisted_names
        }
      }
    }

    dynamic "lambda_function_association" {
      for_each = local.default_behavior.lambda_function_associations

      content {
        event_type   = lambda_function_association.value.event_type
        lambda_arn   = lambda_function_association.value.lambda_arn
        include_body = lambda_function_association.value.include_body
      }
    }

    dynamic "function_association" {
      for_each = local.default_behavior.function_associations

      content {
        event_type   = function_association.value.event_type
        function_arn = function_association.value.function_arn
      }
    }
  }

  dynamic "ordered_cache_behavior" {
    for_each = var.ordered_cache_behaviors

    content {
      path_pattern               = ordered_cache_behavior.value.path_pattern
      target_origin_id           = ordered_cache_behavior.value.target_origin_key
      allowed_methods            = ordered_cache_behavior.value.allowed_methods
      cached_methods             = ordered_cache_behavior.value.cached_methods
      compress                   = ordered_cache_behavior.value.compress
      viewer_protocol_policy     = ordered_cache_behavior.value.viewer_protocol_policy
      cache_policy_id            = ordered_cache_behavior.value.cache_policy_id
      origin_request_policy_id   = ordered_cache_behavior.value.origin_request_policy_id
      response_headers_policy_id = ordered_cache_behavior.value.response_headers_policy_id
      realtime_log_config_arn    = ordered_cache_behavior.value.realtime_log_config_arn
      field_level_encryption_id  = ordered_cache_behavior.value.field_level_encryption_id
      smooth_streaming           = ordered_cache_behavior.value.smooth_streaming
      trusted_key_groups         = ordered_cache_behavior.value.trusted_key_groups
      trusted_signers            = ordered_cache_behavior.value.trusted_signers
      min_ttl                    = ordered_cache_behavior.value.cache_policy_id == null ? ordered_cache_behavior.value.min_ttl : null
      default_ttl                = ordered_cache_behavior.value.cache_policy_id == null ? ordered_cache_behavior.value.default_ttl : null
      max_ttl                    = ordered_cache_behavior.value.cache_policy_id == null ? ordered_cache_behavior.value.max_ttl : null

      dynamic "forwarded_values" {
        for_each = ordered_cache_behavior.value.cache_policy_id == null && ordered_cache_behavior.value.forwarded_values != null ? [ordered_cache_behavior.value.forwarded_values] : []

        content {
          query_string            = forwarded_values.value.query_string
          query_string_cache_keys = forwarded_values.value.query_string_cache_keys
          headers                 = forwarded_values.value.headers

          cookies {
            forward           = forwarded_values.value.cookies_forward
            whitelisted_names = forwarded_values.value.cookies_whitelisted_names
          }
        }
      }

      dynamic "lambda_function_association" {
        for_each = ordered_cache_behavior.value.lambda_function_associations

        content {
          event_type   = lambda_function_association.value.event_type
          lambda_arn   = lambda_function_association.value.lambda_arn
          include_body = lambda_function_association.value.include_body
        }
      }

      dynamic "function_association" {
        for_each = ordered_cache_behavior.value.function_associations

        content {
          event_type   = function_association.value.event_type
          function_arn = function_association.value.function_arn
        }
      }
    }
  }

  dynamic "custom_error_response" {
    for_each = var.custom_error_responses

    content {
      error_code            = custom_error_response.value.error_code
      response_code         = custom_error_response.value.response_code
      response_page_path    = custom_error_response.value.response_page_path
      error_caching_min_ttl = custom_error_response.value.error_caching_min_ttl
    }
  }

  dynamic "logging_config" {
    for_each = var.logging_config == null ? [] : [var.logging_config]

    content {
      bucket          = logging_config.value.bucket
      prefix          = logging_config.value.prefix
      include_cookies = logging_config.value.include_cookies
    }
  }

  restrictions {
    geo_restriction {
      restriction_type = var.geo_restriction_type
      locations        = var.geo_restriction_locations
    }
  }

  viewer_certificate {
    cloudfront_default_certificate = var.acm_certificate_arn == null
    acm_certificate_arn            = var.acm_certificate_arn
    ssl_support_method             = var.acm_certificate_arn == null ? null : "sni-only"
    minimum_protocol_version       = var.acm_certificate_arn == null ? null : var.minimum_protocol_version
  }

  tags = merge(var.tags, { Name = var.name })
}
