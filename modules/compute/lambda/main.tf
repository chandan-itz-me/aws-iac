data "aws_partition" "current" {}

locals {
  is_image = var.package_type == "Image"

  # length()/!= on a sensitive map still carries the sensitive mark, which breaks dynamic for_each.
  has_environment_variables = nonsensitive(length(var.environment_variables) > 0)

  role_arn  = var.create_role ? aws_iam_role.this[0].arn : var.role_arn
  role_name = var.create_role ? aws_iam_role.this[0].name : null

  managed_policy_arns = var.create_role ? toset(concat(
    ["arn:${data.aws_partition.current.partition}:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"],
    var.vpc_config != null ? ["arn:${data.aws_partition.current.partition}:iam::aws:policy/service-role/AWSLambdaVPCAccessExecutionRole"] : [],
    var.tracing_mode != null ? ["arn:${data.aws_partition.current.partition}:iam::aws:policy/AWSXRayDaemonWriteAccess"] : [],
    var.additional_policy_arns,
  )) : toset([])

  qualifier = var.create_alias ? aws_lambda_alias.this[0].name : aws_lambda_function.this.version
}

resource "aws_iam_role" "this" {
  count = var.create_role ? 1 : 0

  name                 = "${var.name}-role"
  permissions_boundary = var.role_permissions_boundary_arn

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Action    = "sts:AssumeRole"
      Principal = { Service = "lambda.amazonaws.com" }
    }]
  })

  tags = merge(var.tags, { Name = "${var.name}-role" })
}

resource "aws_iam_role_policy_attachment" "this" {
  for_each = local.managed_policy_arns

  role       = aws_iam_role.this[0].name
  policy_arn = each.value
}

resource "aws_iam_role_policy" "inline" {
  count = var.create_role && var.inline_policy_json != null ? 1 : 0

  name   = "${var.name}-inline"
  role   = aws_iam_role.this[0].id
  policy = var.inline_policy_json
}

# Created ahead of the function so retention and encryption are never left at defaults.
resource "aws_cloudwatch_log_group" "this" {
  count = var.create_log_group ? 1 : 0

  name              = "/aws/lambda/${var.name}"
  retention_in_days = var.log_retention_in_days
  kms_key_id        = var.log_kms_key_arn

  tags = merge(var.tags, { Name = "/aws/lambda/${var.name}" })
}

resource "aws_lambda_function" "this" {
  function_name = var.name
  description   = var.description
  role          = local.role_arn
  package_type  = var.package_type

  filename          = var.filename
  source_code_hash  = var.source_code_hash
  s3_bucket         = var.s3_bucket
  s3_key            = var.s3_key
  s3_object_version = var.s3_object_version
  image_uri         = var.image_uri

  handler       = local.is_image ? null : var.handler
  runtime       = local.is_image ? null : var.runtime
  layers        = local.is_image ? null : var.layers
  architectures = var.architectures

  memory_size = var.memory_size
  timeout     = var.timeout
  publish     = var.publish
  kms_key_arn = var.kms_key_arn

  reserved_concurrent_executions = var.reserved_concurrent_executions

  dynamic "ephemeral_storage" {
    for_each = var.ephemeral_storage_size != null ? [1] : []

    content {
      size = var.ephemeral_storage_size
    }
  }

  dynamic "environment" {
    for_each = local.has_environment_variables ? [1] : []

    content {
      variables = var.environment_variables
    }
  }

  dynamic "vpc_config" {
    for_each = var.vpc_config != null ? [var.vpc_config] : []

    content {
      subnet_ids         = vpc_config.value.subnet_ids
      security_group_ids = vpc_config.value.security_group_ids
    }
  }

  dynamic "dead_letter_config" {
    for_each = var.dead_letter_target_arn != null ? [1] : []

    content {
      target_arn = var.dead_letter_target_arn
    }
  }

  dynamic "tracing_config" {
    for_each = var.tracing_mode != null ? [1] : []

    content {
      mode = var.tracing_mode
    }
  }

  dynamic "image_config" {
    for_each = local.is_image && var.image_config != null ? [var.image_config] : []

    content {
      command           = image_config.value.command
      entry_point       = image_config.value.entry_point
      working_directory = image_config.value.working_directory
    }
  }

  tags = merge(var.tags, { Name = var.name })

  depends_on = [
    aws_cloudwatch_log_group.this,
    aws_iam_role_policy_attachment.this,
  ]
}

resource "aws_lambda_alias" "this" {
  count = var.create_alias ? 1 : 0

  name             = var.alias_name
  description      = var.alias_description
  function_name    = aws_lambda_function.this.function_name
  function_version = var.alias_function_version != null ? var.alias_function_version : aws_lambda_function.this.version
}

resource "aws_lambda_provisioned_concurrency_config" "this" {
  count = var.provisioned_concurrent_executions != null ? 1 : 0

  function_name                     = aws_lambda_function.this.function_name
  qualifier                         = local.qualifier
  provisioned_concurrent_executions = var.provisioned_concurrent_executions
}

resource "aws_lambda_function_url" "this" {
  count = var.create_function_url ? 1 : 0

  function_name      = aws_lambda_function.this.function_name
  qualifier          = var.function_url_qualifier
  authorization_type = var.function_url_authorization_type
  invoke_mode        = var.function_url_invoke_mode

  dynamic "cors" {
    for_each = var.function_url_cors != null ? [var.function_url_cors] : []

    content {
      allow_credentials = cors.value.allow_credentials
      allow_headers     = cors.value.allow_headers
      allow_methods     = cors.value.allow_methods
      allow_origins     = cors.value.allow_origins
      expose_headers    = cors.value.expose_headers
      max_age           = cors.value.max_age
    }
  }
}

resource "aws_lambda_permission" "this" {
  for_each = var.permissions

  statement_id           = each.key
  action                 = each.value.action
  function_name          = aws_lambda_function.this.function_name
  qualifier              = each.value.qualifier
  principal              = each.value.principal
  source_arn             = each.value.source_arn
  source_account         = each.value.source_account
  principal_org_id       = each.value.principal_org_id
  event_source_token     = each.value.event_source_token
  function_url_auth_type = each.value.function_url_auth_type
}

resource "aws_lambda_event_source_mapping" "this" {
  for_each = var.event_source_mappings

  function_name = var.create_alias ? aws_lambda_alias.this[0].arn : aws_lambda_function.this.arn

  event_source_arn = each.value.event_source_arn
  enabled          = each.value.enabled

  batch_size                         = each.value.batch_size
  maximum_batching_window_in_seconds = each.value.maximum_batching_window_in_seconds
  starting_position                  = each.value.starting_position
  starting_position_timestamp        = each.value.starting_position_timestamp
  parallelization_factor             = each.value.parallelization_factor
  maximum_record_age_in_seconds      = each.value.maximum_record_age_in_seconds
  maximum_retry_attempts             = each.value.maximum_retry_attempts
  bisect_batch_on_function_error     = each.value.bisect_batch_on_function_error
  function_response_types            = each.value.function_response_types

  dynamic "filter_criteria" {
    for_each = length(each.value.filter_patterns) > 0 ? [1] : []

    content {
      dynamic "filter" {
        for_each = each.value.filter_patterns

        content {
          pattern = filter.value
        }
      }
    }
  }

  dynamic "scaling_config" {
    for_each = each.value.maximum_concurrency != null ? [1] : []

    content {
      maximum_concurrency = each.value.maximum_concurrency
    }
  }

  dynamic "destination_config" {
    for_each = each.value.on_failure_destination_arn != null ? [1] : []

    content {
      on_failure {
        destination_arn = each.value.on_failure_destination_arn
      }
    }
  }

  tags = merge(var.tags, { Name = "${var.name}-${each.key}" })
}
