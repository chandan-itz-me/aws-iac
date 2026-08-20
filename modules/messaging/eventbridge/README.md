# messaging/eventbridge

Wires up EventBridge rules, targets and EventBridge Scheduler schedules against either a
module-created custom bus or an existing bus such as `default`. Rules are declared as a
map and validated so that exactly one of an event pattern or a schedule expression is
set. An optional target IAM role, Lambda invoke permissions and event archives are included.

## Usage

```hcl
module "order_bus" {
  source = "git::https://github.com/chandan-itz-me/aws-iac.git//modules/messaging/eventbridge?ref=v1.0.0"

  name       = "prod-orders"
  create_bus = true

  rules = {
    order_created = {
      description   = "Route order.created events to the fulfilment queue"
      event_pattern = jsonencode({ source = ["app.orders"], detail-type = ["order.created"] })
    }
  }

  targets = {
    fulfilment_queue = {
      rule_key        = "order_created"
      arn             = module.orders_queue.queue_arn
      dead_letter_arn = module.orders_queue.dead_letter_queue_arn

      retry_policy = {
        maximum_retry_attempts = 3
      }
    }
  }

  create_target_role = true

  tags = {
    Environment = "prod"
    ManagedBy   = "terraform"
  }
}
```

## Purpose

Creates EventBridge event buses, rules, targets, permissions, archives, and optional
connections or API destinations declared by the inputs.

## Prerequisites and permissions

Define event patterns or schedules and target ARNs. The deployer needs EventBridge,
IAM PassRole, Lambda permission, and target-service permissions as applicable. Target
roles must trust `events.amazonaws.com` and be least-privilege.

## Implementation steps and configuration

Configure bus names, `rules`, target input/transform settings, retry/dead-letter policy,
and archive/retention options. Keep patterns narrow, set DLQs for important events,
and prevent recursive rules. Empty maps create no rules or targets.

## Composition, outputs, and operations

Feed Lambda, SQS, SNS, or Step Functions ARNs from sibling modules. Use bus, rule, target,
archive, and connection outputs in IAM and producer configuration. Plan/apply a saved
plan, test a representative event, and remove targets before destroy. Pin release tags;
check missing permissions, malformed patterns, bus region, target retries, and DLQ
configuration when delivery fails.

Validate representative events and record target retry/DLQ behavior. Terraform creates
routing configuration but cannot guarantee target processing success.

`terraform-docs` generates the variable/output tables in CI.
<!-- BEGIN_TF_DOCS -->
<!-- END_TF_DOCS -->
