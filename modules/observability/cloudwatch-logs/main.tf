locals {
  log_group_names = { for k, g in var.log_groups : k => coalesce(g.name, "${var.name}/${k}") }
}

resource "aws_cloudwatch_log_group" "this" {
  for_each = var.log_groups

  name              = local.log_group_names[each.key]
  retention_in_days = coalesce(each.value.retention_in_days, var.retention_in_days)
  kms_key_id        = try(coalesce(each.value.kms_key_id, var.kms_key_id), null)
  log_group_class   = each.value.log_group_class
  skip_destroy      = each.value.skip_destroy

  tags = merge(var.tags, each.value.tags, { Name = local.log_group_names[each.key] })
}

resource "aws_cloudwatch_log_stream" "this" {
  for_each = var.log_streams

  name           = coalesce(each.value.name, each.key)
  log_group_name = aws_cloudwatch_log_group.this[each.value.log_group_key].name
}

resource "aws_cloudwatch_log_metric_filter" "this" {
  for_each = var.metric_filters

  name           = coalesce(each.value.name, "${var.name}-${each.key}")
  pattern        = each.value.pattern
  log_group_name = aws_cloudwatch_log_group.this[each.value.log_group_key].name

  metric_transformation {
    name          = each.value.metric_transformation.name
    namespace     = each.value.metric_transformation.namespace
    value         = each.value.metric_transformation.value
    default_value = each.value.metric_transformation.default_value
    unit          = each.value.metric_transformation.unit
    dimensions    = each.value.metric_transformation.dimensions
  }
}

resource "aws_cloudwatch_log_subscription_filter" "this" {
  for_each = var.subscription_filters

  name            = coalesce(each.value.name, "${var.name}-${each.key}")
  log_group_name  = aws_cloudwatch_log_group.this[each.value.log_group_key].name
  filter_pattern  = each.value.filter_pattern
  destination_arn = each.value.destination_arn
  role_arn        = each.value.role_arn
  distribution    = each.value.distribution
}

data "aws_iam_policy_document" "resource_policy" {
  count = var.create_resource_policy && var.resource_policy_json == null ? 1 : 0

  statement {
    sid    = "AllowServiceLogDelivery"
    effect = "Allow"

    actions = [
      "logs:CreateLogStream",
      "logs:PutLogEvents",
    ]

    resources = length(var.resource_policy_resource_arns) > 0 ? var.resource_policy_resource_arns : [
      for g in aws_cloudwatch_log_group.this : "${g.arn}:*"
    ]

    principals {
      type        = "Service"
      identifiers = var.resource_policy_service_principals
    }
  }
}

resource "aws_cloudwatch_log_resource_policy" "this" {
  count = var.create_resource_policy ? 1 : 0

  policy_name     = "${var.name}-log-delivery"
  policy_document = var.resource_policy_json != null ? var.resource_policy_json : data.aws_iam_policy_document.resource_policy[0].json
}

resource "aws_cloudwatch_query_definition" "this" {
  for_each = var.query_definitions

  name         = coalesce(each.value.name, "${var.name}/${each.key}")
  query_string = each.value.query_string

  log_group_names = concat(
    [for k in each.value.log_group_keys : aws_cloudwatch_log_group.this[k].name],
    each.value.log_group_names
  )
}
