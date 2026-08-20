resource "aws_cloudwatch_metric_alarm" "this" {
  for_each = var.metric_alarms

  alarm_name        = "${var.name}-${each.key}"
  alarm_description = each.value.alarm_description
  actions_enabled   = each.value.actions_enabled

  comparison_operator = each.value.comparison_operator
  evaluation_periods  = each.value.evaluation_periods
  datapoints_to_alarm = each.value.datapoints_to_alarm
  threshold           = each.value.threshold
  threshold_metric_id = each.value.threshold_metric_id
  treat_missing_data  = each.value.treat_missing_data

  metric_name        = each.value.metric_name
  namespace          = each.value.namespace
  period             = each.value.period
  statistic          = each.value.statistic
  extended_statistic = each.value.extended_statistic
  unit               = each.value.unit
  dimensions         = each.value.dimensions

  alarm_actions             = coalesce(each.value.alarm_actions, var.default_alarm_actions)
  ok_actions                = coalesce(each.value.ok_actions, var.default_ok_actions)
  insufficient_data_actions = coalesce(each.value.insufficient_data_actions, var.default_insufficient_data_actions)

  dynamic "metric_query" {
    for_each = { for q in each.value.metric_query : q.id => q }

    content {
      id          = metric_query.value.id
      account_id  = metric_query.value.account_id
      expression  = metric_query.value.expression
      label       = metric_query.value.label
      period      = metric_query.value.period
      return_data = metric_query.value.return_data

      dynamic "metric" {
        for_each = metric_query.value.metric == null ? [] : [metric_query.value.metric]

        content {
          metric_name = metric.value.metric_name
          namespace   = metric.value.namespace
          period      = metric.value.period
          stat        = metric.value.stat
          unit        = metric.value.unit
          dimensions  = metric.value.dimensions
        }
      }
    }
  }

  tags = merge(var.tags, { Name = "${var.name}-${each.key}" })
}

resource "aws_cloudwatch_composite_alarm" "this" {
  for_each = var.composite_alarms

  alarm_name        = "${var.name}-${each.key}"
  alarm_description = each.value.alarm_description
  actions_enabled   = each.value.actions_enabled
  alarm_rule        = each.value.alarm_rule

  alarm_actions             = coalesce(each.value.alarm_actions, var.default_alarm_actions)
  ok_actions                = coalesce(each.value.ok_actions, var.default_ok_actions)
  insufficient_data_actions = coalesce(each.value.insufficient_data_actions, var.default_insufficient_data_actions)

  dynamic "actions_suppressor" {
    for_each = each.value.actions_suppressor == null ? [] : [each.value.actions_suppressor]

    content {
      alarm            = actions_suppressor.value.alarm
      extension_period = actions_suppressor.value.extension_period
      wait_period      = actions_suppressor.value.wait_period
    }
  }

  tags = merge(var.tags, { Name = "${var.name}-${each.key}" })
}

resource "aws_cloudwatch_dashboard" "this" {
  for_each = var.dashboards

  dashboard_name = coalesce(each.value.dashboard_name, "${var.name}-${each.key}")
  dashboard_body = each.value.dashboard_body
}
