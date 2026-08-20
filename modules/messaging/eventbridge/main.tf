locals {
  bus_name = var.create_bus ? aws_cloudwatch_event_bus.this[0].name : coalesce(var.bus_name, "default")
  bus_arn  = var.create_bus ? aws_cloudwatch_event_bus.this[0].arn : data.aws_cloudwatch_event_bus.this[0].arn

  target_role_arn = var.create_target_role ? aws_iam_role.target[0].arn : null

  role_resource_arns = length(var.target_role_resource_arns) > 0 ? var.target_role_resource_arns : distinct([for t in var.targets : t.arn])
}

resource "aws_cloudwatch_event_bus" "this" {
  count = var.create_bus ? 1 : 0

  name               = coalesce(var.bus_name, var.name)
  description        = var.bus_description
  event_source_name  = var.bus_event_source_name
  kms_key_identifier = var.bus_kms_key_identifier

  tags = merge(var.tags, { Name = coalesce(var.bus_name, var.name) })
}

data "aws_cloudwatch_event_bus" "this" {
  count = var.create_bus ? 0 : 1

  name = coalesce(var.bus_name, "default")
}

resource "aws_cloudwatch_event_bus_policy" "this" {
  count = var.create_bus && var.bus_policy_json != null ? 1 : 0

  event_bus_name = aws_cloudwatch_event_bus.this[0].name
  policy         = var.bus_policy_json
}

resource "aws_cloudwatch_event_archive" "this" {
  for_each = var.archives

  name             = coalesce(each.value.name, "${var.name}-${each.key}")
  event_source_arn = local.bus_arn
  description      = each.value.description
  event_pattern    = each.value.event_pattern
  retention_days   = each.value.retention_days
}

resource "aws_cloudwatch_event_rule" "this" {
  for_each = var.rules

  name           = coalesce(each.value.name, "${var.name}-${each.key}")
  description    = each.value.description
  event_bus_name = local.bus_name

  event_pattern       = each.value.event_pattern
  schedule_expression = each.value.schedule_expression
  state               = each.value.state
  role_arn            = each.value.role_arn
  force_destroy       = each.value.force_destroy

  tags = merge(var.tags, { Name = coalesce(each.value.name, "${var.name}-${each.key}") })
}

resource "aws_cloudwatch_event_target" "this" {
  for_each = var.targets

  rule           = aws_cloudwatch_event_rule.this[each.value.rule_key].name
  event_bus_name = local.bus_name
  target_id      = coalesce(each.value.target_id, each.key)
  arn            = each.value.arn
  role_arn       = try(coalesce(each.value.role_arn, local.target_role_arn), null)
  input          = each.value.input
  input_path     = each.value.input_path

  dynamic "input_transformer" {
    for_each = each.value.input_transformer == null ? [] : [each.value.input_transformer]

    content {
      input_paths    = input_transformer.value.input_paths
      input_template = input_transformer.value.input_template
    }
  }

  dynamic "retry_policy" {
    for_each = each.value.retry_policy == null ? [] : [each.value.retry_policy]

    content {
      maximum_event_age_in_seconds = retry_policy.value.maximum_event_age_in_seconds
      maximum_retry_attempts       = retry_policy.value.maximum_retry_attempts
    }
  }

  dynamic "dead_letter_config" {
    for_each = each.value.dead_letter_arn == null ? [] : [each.value.dead_letter_arn]

    content {
      arn = dead_letter_config.value
    }
  }

  dynamic "run_command_targets" {
    for_each = each.value.run_command_targets

    content {
      key    = run_command_targets.value.key
      values = run_command_targets.value.values
    }
  }

  dynamic "ecs_target" {
    for_each = each.value.ecs_target == null ? [] : [each.value.ecs_target]

    content {
      task_definition_arn     = ecs_target.value.task_definition_arn
      task_count              = ecs_target.value.task_count
      launch_type             = ecs_target.value.launch_type
      platform_version        = ecs_target.value.platform_version
      group                   = ecs_target.value.group
      enable_ecs_managed_tags = ecs_target.value.enable_ecs_managed_tags
      enable_execute_command  = ecs_target.value.enable_execute_command
      propagate_tags          = ecs_target.value.propagate_tags
      tags                    = ecs_target.value.tags

      dynamic "network_configuration" {
        for_each = ecs_target.value.network_configuration == null ? [] : [ecs_target.value.network_configuration]

        content {
          subnets          = network_configuration.value.subnets
          security_groups  = network_configuration.value.security_groups
          assign_public_ip = network_configuration.value.assign_public_ip
        }
      }
    }
  }

  dynamic "batch_target" {
    for_each = each.value.batch_target == null ? [] : [each.value.batch_target]

    content {
      job_definition = batch_target.value.job_definition
      job_name       = batch_target.value.job_name
      array_size     = batch_target.value.array_size
      job_attempts   = batch_target.value.job_attempts
    }
  }

  dynamic "http_target" {
    for_each = each.value.http_target == null ? [] : [each.value.http_target]

    content {
      path_parameter_values   = http_target.value.path_parameter_values
      query_string_parameters = http_target.value.query_string_parameters
      header_parameters       = http_target.value.header_parameters
    }
  }

  dynamic "sqs_target" {
    for_each = each.value.sqs_message_group_id == null ? [] : [each.value.sqs_message_group_id]

    content {
      message_group_id = sqs_target.value
    }
  }
}

data "aws_iam_policy_document" "target_assume_role" {
  count = var.create_target_role ? 1 : 0

  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["events.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "target" {
  count = var.create_target_role ? 1 : 0

  name               = "${var.name}-eventbridge-target"
  assume_role_policy = data.aws_iam_policy_document.target_assume_role[0].json

  tags = merge(var.tags, { Name = "${var.name}-eventbridge-target" })
}

data "aws_iam_policy_document" "target" {
  count = var.create_target_role && length(local.role_resource_arns) > 0 ? 1 : 0

  statement {
    effect    = "Allow"
    actions   = var.target_role_actions
    resources = local.role_resource_arns
  }
}

resource "aws_iam_role_policy" "target" {
  count = var.create_target_role && length(local.role_resource_arns) > 0 ? 1 : 0

  name   = "${var.name}-eventbridge-target"
  role   = aws_iam_role.target[0].id
  policy = data.aws_iam_policy_document.target[0].json
}

resource "aws_lambda_permission" "this" {
  for_each = var.lambda_permissions

  statement_id  = coalesce(each.value.statement_id, "AllowExecutionFromEventBridge-${each.key}")
  action        = "lambda:InvokeFunction"
  function_name = each.value.function_name
  qualifier     = each.value.qualifier
  principal     = each.value.principal

  source_arn = each.value.source_arn != null ? each.value.source_arn : (
    each.value.rule_key != null ? aws_cloudwatch_event_rule.this[each.value.rule_key].arn : null
  )
}

resource "aws_scheduler_schedule" "this" {
  for_each = var.schedules

  name                         = coalesce(each.value.name, "${var.name}-${each.key}")
  group_name                   = each.value.group_name
  description                  = each.value.description
  state                        = each.value.state
  schedule_expression          = each.value.schedule_expression
  schedule_expression_timezone = each.value.schedule_expression_timezone
  start_date                   = each.value.start_date
  end_date                     = each.value.end_date
  kms_key_arn                  = each.value.kms_key_arn

  flexible_time_window {
    mode                      = each.value.flexible_time_window.mode
    maximum_window_in_minutes = each.value.flexible_time_window.maximum_window_in_minutes
  }

  target {
    arn      = each.value.target.arn
    role_arn = each.value.target.role_arn
    input    = each.value.target.input

    dynamic "dead_letter_config" {
      for_each = each.value.target.dead_letter_arn == null ? [] : [each.value.target.dead_letter_arn]

      content {
        arn = dead_letter_config.value
      }
    }

    dynamic "retry_policy" {
      for_each = each.value.target.retry_policy == null ? [] : [each.value.target.retry_policy]

      content {
        maximum_event_age_in_seconds = retry_policy.value.maximum_event_age_in_seconds
        maximum_retry_attempts       = retry_policy.value.maximum_retry_attempts
      }
    }
  }
}
