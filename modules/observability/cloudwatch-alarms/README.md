# observability/cloudwatch-alarms

Declares CloudWatch metric alarms, composite alarms and dashboards from maps, with
module-level default action ARNs so individual alarms only override what differs. Metric
alarms accept either a plain metric or a `metric_query` list for math and anomaly
detection expressions, and validation rejects mixing the two.

## Usage

```hcl
module "api_alarms" {
  source = "git::https://github.com/chandan-itz-me/aws-iac.git//modules/observability/cloudwatch-alarms?ref=v1.0.0"

  name                  = "prod-api"
  default_alarm_actions = [module.alerts_topic.topic_arn]
  default_ok_actions    = [module.alerts_topic.topic_arn]

  metric_alarms = {
    "5xx-rate" = {
      alarm_description   = "Elevated 5xx responses from the public ALB"
      comparison_operator = "GreaterThanThreshold"
      evaluation_periods  = 3
      datapoints_to_alarm = 2
      metric_name         = "HTTPCode_ELB_5XX_Count"
      namespace           = "AWS/ApplicationELB"
      period              = 60
      statistic           = "Sum"
      threshold           = 10
      treat_missing_data  = "notBreaching"

      dimensions = {
        LoadBalancer = "app/prod-api/0123456789abcdef"
      }
    }
  }

  composite_alarms = {
    "service-degraded" = {
      alarm_rule = "ALARM(prod-api-5xx-rate)"
    }
  }

  tags = {
    Environment = "prod"
    ManagedBy   = "terraform"
  }
}
```

## Purpose

Creates metric alarms, composite alarms, and dashboards from maps of definitions, with
shared default alarm/OK/insufficient-data actions.

## Prerequisites and permissions

Know the metric namespace, dimensions, periods, thresholds, and notification ARNs. The
deployer needs CloudWatch alarm/dashboard and SNS action permissions. Actions are not
created by this module; wire them to an SNS topic or incident system.

## Implementation steps and configuration

Define metric alarms first, then composite alarm references and dashboard bodies. Set
defaults only when every alarm may use them; override per alarm for criticality. Use
missing-data treatment deliberately and avoid sensitive dashboard text.

## Composition, outputs, and operations

Feed `module.sns.topic_arns` into action lists and use outputs for ECS, Lambda, RDS,
ALB, and queue monitoring. Outputs expose alarm/dashboard ARN and name maps. Plan/apply,
test alarm actions with a controlled signal, and remove dashboards after dependents.
Pin releases; troubleshoot metric dimensions, region, action permissions, composite
references, and dashboard JSON.

Validate action delivery and missing-data behavior with controlled metrics. Thresholds
and incident ownership remain operations decisions.

`terraform-docs` generates the variable/output tables in CI.
<!-- BEGIN_TF_DOCS -->
<!-- END_TF_DOCS -->
