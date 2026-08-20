# observability/cloudtrail

Creates a CloudTrail trail together with an optional hardened S3 log bucket and an
optional CloudWatch log group with its delivery role. The bucket policy grants only
the CloudTrail service principal for this trail and denies non-TLS access. Event
selectors, advanced event selectors and Insights are all driven from variables so a
single module call can cover management, data and Insights events.

## Usage

```hcl
module "cloudtrail" {
  source = "git::https://github.com/chandan-itz-me/aws-iac.git//modules/observability/cloudtrail?ref=v1.0.0"

  name                  = "prod-org"
  is_multi_region_trail = true

  create_cloudwatch_log_group = true

  advanced_event_selectors = {
    management = {
      field_selector = [
        {
          field  = "eventCategory"
          equals = ["Management"]
        }
      ]
    }
  }

  insight_selectors = ["ApiErrorRateInsight"]

  tags = {
    Environment = "prod"
    ManagedBy   = "terraform"
  }
}
```

## Purpose

Creates a CloudTrail trail with an encrypted/versioned S3 destination, optional
CloudWatch Logs delivery role/group, selectors, lifecycle, SNS notification, and
organization/multi-region settings.

## Prerequisites and permissions

Choose a trail name and event selectors. The deployer needs CloudTrail, S3, IAM
PassRole, CloudWatch Logs, SNS, and KMS permissions as enabled. Organization trails
require the organization context and delegated permissions.

## Implementation steps and configuration

Set logging, region/global-event, validation, selectors, and destination options. Use
customer KMS keys with policies for CloudTrail and the log consumer, retain logs under
an approved lifecycle, and avoid logging sensitive payload assumptions. Existing bucket
or log-group inputs are supported where the module exposes them.

## Composition and outputs

Feed `module.kms.key_arn` and `module.cloudwatch_logs.log_group_arn`; use trail ARN/ID,
S3 bucket, log group, role, and KMS outputs in security operations and alarms.

## Operations

Plan/apply, generate a known API event, and verify delivery and validation. Destroy
only with an audit-retention decision. Pin releases; troubleshoot bucket policy,
CloudTrail KMS access, PassRole, organization scope, region, and log-group ARN format.

Validate delivery from a known API action and retain selector evidence. This module does
not replace organization-wide monitoring, triage, or retention governance.

`terraform-docs` generates the variable/output tables in CI.
<!-- BEGIN_TF_DOCS -->
<!-- END_TF_DOCS -->
