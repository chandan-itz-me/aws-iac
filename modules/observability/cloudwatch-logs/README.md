# observability/cloudwatch-logs

Creates a set of CloudWatch log groups with a sane default retention and optional KMS
encryption, plus the metric filters, subscription filters, log streams and saved Logs
Insights queries that usually accompany them. Everything is expressed as maps keyed by a
stable logical name so entries can be added or removed without churning addresses.

## Usage

```hcl
module "app_logs" {
  source = "git::https://github.com/chandan-itz-me/aws-iac.git//modules/observability/cloudwatch-logs?ref=v1.0.0"

  name              = "prod-api"
  retention_in_days = 90
  kms_key_id        = aws_kms_key.logs.arn

  log_groups = {
    application = {}
    access      = { retention_in_days = 30 }
  }

  metric_filters = {
    errors = {
      log_group_key = "application"
      pattern       = "{ $.level = \"ERROR\" }"

      metric_transformation = {
        name          = "ApplicationErrors"
        namespace     = "prod/api"
        value         = "1"
        default_value = "0"
      }
    }
  }

  tags = {
    Environment = "prod"
    ManagedBy   = "terraform"
  }
}
```

## Purpose

Creates CloudWatch log groups, streams, metric filters, subscription filters, resource
policies, and query definitions. It does not automatically attach application services.

## Prerequisites and permissions

Choose log-group names, retention, KMS key, streams, filters, destinations, and query
definitions. The deployer needs CloudWatch Logs and KMS permissions; subscription
destinations require their service-specific permissions and resource policies.

## Implementation steps and configuration

Set default retention/KMS, then add `log_groups`, `log_streams`, metric filters, and
subscriptions. Keep resource policies narrow and redact secrets from queries/metrics.
Use finite retention unless compliance requires otherwise. Empty maps create no child
resources beyond the primary behavior defined by the module.

## Composition and outputs

Pass log-group names/ARNs to Lambda, API Gateway, ECS, and CloudTrail configurations;
use filter and query IDs for alarms and operational dashboards. Outputs include names,
ARNs, stream/filter/subscription/query IDs, and resource policy name.

## Operations

Plan/apply, emit a test event, and verify retention/encryption and delivery. Destroy
subscriptions before groups. Pin releases and review retention changes. Troubleshoot
KMS grants, service principals, destination policy, malformed patterns, and region.

Validate delivery from each producer and review retention. Producers must avoid writing
credentials or personal data because this module does not redact payloads.

`terraform-docs` generates the variable/output tables in CI.
<!-- BEGIN_TF_DOCS -->
<!-- END_TF_DOCS -->
