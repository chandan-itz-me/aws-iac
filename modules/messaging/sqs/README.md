# messaging/sqs

Creates an SQS queue with long polling and encryption at rest enabled by default, an
optional module-managed dead letter queue wired through a redrive policy, and a queue
policy that always denies non-TLS access. Publisher access for SNS, EventBridge and S3
notifications is granted through scoped `aws:SourceArn` conditions.

## Usage

```hcl
module "orders_queue" {
  source = "git::https://github.com/chandan-itz-me/aws-iac.git//modules/messaging/sqs?ref=v1.0.0"

  name                       = "prod-orders"
  visibility_timeout_seconds = 120

  create_dead_letter_queue      = true
  dead_letter_max_receive_count = 3

  allowed_sns_topic_arns = [module.order_events.topic_arn]

  tags = {
    Environment = "prod"
    ManagedBy   = "terraform"
  }
}
```

## Purpose

Creates standard or FIFO SQS queues, optional dead-letter queues and redrive policies,
queue policies, encryption, and configured redrive allow policies.

## Prerequisites and permissions

Select queue names, visibility timeout, retention, and encryption. The deployer needs
SQS, KMS, and IAM policy permissions. Producers and consumers need only the queue
actions they perform; use a KMS key policy for encrypted queues.

## Implementation steps and configuration

Set `queues` entries and, for each workload, tune visibility timeout, receive wait,
retention, FIFO deduplication, KMS, and DLQ settings. Ensure consumer timeout exceeds
processing time and configure alarms for age/depth. Empty maps create no queue.

## Composition, outputs, and operations

Feed queue ARN/URL into Lambda event sources, ECS workers, SNS subscriptions, or
EventBridge targets. Use queue IDs, names, ARNs, URLs, and DLQ outputs for IAM and
application configuration. Plan/apply, test send/receive, and drain or archive before
destroy. Pin releases; troubleshoot FIFO naming, redrive permissions, visibility
timeouts, KMS access, and cross-account policies.

Validate redrive behavior with a disposable queue and alert on age as well as depth.
Consumer concurrency and poison-message handling are outside this module.

`terraform-docs` generates the variable/output tables in CI.
<!-- BEGIN_TF_DOCS -->
<!-- END_TF_DOCS -->
