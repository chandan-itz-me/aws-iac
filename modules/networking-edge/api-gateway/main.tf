locals {
  is_v2   = contains(["HTTP", "WEBSOCKET"], var.protocol)
  is_rest = var.protocol == "REST"

  api_id                = one(aws_apigatewayv2_api.this[*].id)
  vpc_link_id           = one(aws_apigatewayv2_vpc_link.this[*].id)
  log_destination_arn   = var.create_log_group ? one(aws_cloudwatch_log_group.this[*].arn) : var.access_log_destination_arn
  enable_access_logging = var.create_log_group || var.access_log_destination_arn != null

  execution_arn = try(
    one(aws_apigatewayv2_api.this[*].execution_arn),
    one(aws_api_gateway_rest_api.this[*].execution_arn),
    null
  )
}

resource "aws_cloudwatch_log_group" "this" {
  count = var.create_log_group ? 1 : 0

  name              = coalesce(var.log_group_name, "/aws/apigateway/${var.name}")
  retention_in_days = var.log_retention_in_days
  kms_key_id        = var.log_group_kms_key_arn

  tags = merge(var.tags, { Name = "${var.name}-access-logs" })
}

resource "aws_apigatewayv2_api" "this" {
  count = local.is_v2 ? 1 : 0

  name                         = var.name
  description                  = var.description
  protocol_type                = var.protocol
  route_selection_expression   = var.route_selection_expression
  api_key_selection_expression = var.api_key_selection_expression
  disable_execute_api_endpoint = var.disable_execute_api_endpoint

  dynamic "cors_configuration" {
    for_each = var.protocol == "HTTP" && var.cors_configuration != null ? [var.cors_configuration] : []

    content {
      allow_credentials = cors_configuration.value.allow_credentials
      allow_headers     = cors_configuration.value.allow_headers
      allow_methods     = cors_configuration.value.allow_methods
      allow_origins     = cors_configuration.value.allow_origins
      expose_headers    = cors_configuration.value.expose_headers
      max_age           = cors_configuration.value.max_age
    }
  }

  tags = merge(var.tags, { Name = var.name })
}

resource "aws_apigatewayv2_vpc_link" "this" {
  count = local.is_v2 && var.create_vpc_link ? 1 : 0

  name               = "${var.name}-vpc-link"
  security_group_ids = var.vpc_link_security_group_ids
  subnet_ids         = var.vpc_link_subnet_ids

  tags = merge(var.tags, { Name = "${var.name}-vpc-link" })
}

resource "aws_apigatewayv2_integration" "this" {
  for_each = local.is_v2 ? var.integrations : {}

  api_id                        = local.api_id
  integration_type              = each.value.integration_type
  integration_uri               = each.value.integration_uri
  integration_method            = each.value.integration_method
  integration_subtype           = each.value.integration_subtype
  payload_format_version        = each.value.payload_format_version
  timeout_milliseconds          = each.value.timeout_milliseconds
  connection_type               = each.value.connection_type
  connection_id                 = each.value.use_module_vpc_link ? local.vpc_link_id : each.value.connection_id
  request_parameters            = each.value.request_parameters
  request_templates             = each.value.request_templates
  template_selection_expression = each.value.template_selection_expression
  passthrough_behavior          = each.value.passthrough_behavior
  description                   = each.value.description
}

resource "aws_apigatewayv2_authorizer" "this" {
  for_each = local.is_v2 ? var.authorizers : {}

  api_id                            = local.api_id
  name                              = each.key
  authorizer_type                   = each.value.authorizer_type
  identity_sources                  = each.value.identity_sources
  authorizer_uri                    = each.value.authorizer_uri
  authorizer_payload_format_version = each.value.authorizer_payload_format_version
  authorizer_result_ttl_in_seconds  = each.value.authorizer_result_ttl_in_seconds
  authorizer_credentials_arn        = each.value.authorizer_credentials_arn
  enable_simple_responses           = each.value.enable_simple_responses

  dynamic "jwt_configuration" {
    for_each = each.value.jwt_configuration == null ? [] : [each.value.jwt_configuration]

    content {
      audience = jwt_configuration.value.audience
      issuer   = jwt_configuration.value.issuer
    }
  }
}

resource "aws_apigatewayv2_route" "this" {
  for_each = local.is_v2 ? var.routes : {}

  api_id               = local.api_id
  route_key            = each.key
  target               = try("integrations/${aws_apigatewayv2_integration.this[each.value.integration_key].id}", null)
  authorization_type   = each.value.authorization_type
  authorizer_id        = try(aws_apigatewayv2_authorizer.this[each.value.authorizer_key].id, each.value.authorizer_id)
  authorization_scopes = each.value.authorization_scopes
  api_key_required     = each.value.api_key_required
  operation_name       = each.value.operation_name
}

resource "aws_apigatewayv2_stage" "this" {
  count = local.is_v2 ? 1 : 0

  api_id          = local.api_id
  name            = var.stage_name
  description     = var.stage_description
  auto_deploy     = var.auto_deploy
  stage_variables = var.stage_variables

  dynamic "access_log_settings" {
    for_each = local.enable_access_logging ? [1] : []

    content {
      destination_arn = local.log_destination_arn
      format          = var.access_log_format
    }
  }

  default_route_settings {
    detailed_metrics_enabled = var.detailed_metrics_enabled
    throttling_burst_limit   = var.throttling_burst_limit
    throttling_rate_limit    = var.throttling_rate_limit
    logging_level            = var.protocol == "WEBSOCKET" ? var.logging_level : null
    data_trace_enabled       = var.protocol == "WEBSOCKET" ? var.data_trace_enabled : null
  }

  tags = merge(var.tags, { Name = "${var.name}-${var.stage_name}" })

  depends_on = [aws_apigatewayv2_route.this]
}

resource "aws_apigatewayv2_domain_name" "this" {
  count = local.is_v2 && var.create_domain_name ? 1 : 0

  domain_name = var.domain_name

  domain_name_configuration {
    certificate_arn = var.domain_certificate_arn
    endpoint_type   = "REGIONAL"
    security_policy = "TLS_1_2"
  }

  tags = merge(var.tags, { Name = var.domain_name })
}

resource "aws_apigatewayv2_api_mapping" "this" {
  count = local.is_v2 && var.create_domain_name ? 1 : 0

  api_id          = local.api_id
  domain_name     = aws_apigatewayv2_domain_name.this[0].id
  stage           = aws_apigatewayv2_stage.this[0].id
  api_mapping_key = var.api_mapping_key
}

resource "aws_lambda_permission" "this" {
  for_each = var.lambda_permissions

  statement_id  = coalesce(each.value.statement_id, "AllowInvokeFrom-${var.name}-${each.key}")
  action        = "lambda:InvokeFunction"
  function_name = each.value.function_name
  qualifier     = each.value.qualifier
  principal     = "apigateway.amazonaws.com"
  source_arn    = coalesce(each.value.source_arn, "${local.execution_arn}/*/*")
}

resource "aws_api_gateway_rest_api" "this" {
  count = local.is_rest ? 1 : 0

  name                         = var.name
  description                  = var.description
  body                         = var.openapi_body
  put_rest_api_mode            = var.put_rest_api_mode
  disable_execute_api_endpoint = var.disable_execute_api_endpoint
  api_key_source               = var.api_key_source
  minimum_compression_size     = var.minimum_compression_size

  endpoint_configuration {
    types            = var.rest_endpoint_types
    vpc_endpoint_ids = var.rest_vpc_endpoint_ids
  }

  tags = merge(var.tags, { Name = var.name })
}

resource "aws_api_gateway_deployment" "this" {
  count = local.is_rest ? 1 : 0

  rest_api_id = aws_api_gateway_rest_api.this[0].id

  triggers = {
    redeployment = sha1(jsonencode(aws_api_gateway_rest_api.this[0].body))
  }

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_api_gateway_stage" "this" {
  count = local.is_rest ? 1 : 0

  rest_api_id           = aws_api_gateway_rest_api.this[0].id
  deployment_id         = aws_api_gateway_deployment.this[0].id
  stage_name            = var.stage_name
  description           = var.stage_description
  xray_tracing_enabled  = var.xray_tracing_enabled
  cache_cluster_enabled = var.cache_cluster_enabled
  cache_cluster_size    = var.cache_cluster_enabled ? var.cache_cluster_size : null
  variables             = var.stage_variables

  dynamic "access_log_settings" {
    for_each = local.enable_access_logging ? [1] : []

    content {
      destination_arn = local.log_destination_arn
      format          = var.access_log_format
    }
  }

  tags = merge(var.tags, { Name = "${var.name}-${var.stage_name}" })
}

resource "aws_api_gateway_method_settings" "this" {
  count = local.is_rest ? 1 : 0

  rest_api_id = aws_api_gateway_rest_api.this[0].id
  stage_name  = aws_api_gateway_stage.this[0].stage_name
  method_path = "*/*"

  settings {
    metrics_enabled        = var.detailed_metrics_enabled
    logging_level          = var.logging_level
    data_trace_enabled     = var.data_trace_enabled
    throttling_burst_limit = var.throttling_burst_limit
    throttling_rate_limit  = var.throttling_rate_limit
  }
}
