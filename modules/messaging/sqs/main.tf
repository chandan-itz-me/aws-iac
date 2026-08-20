locals {
  fifo_suffix = var.fifo_queue ? ".fifo" : ""

  # name_prefix cannot carry the mandatory .fifo suffix, so it is ignored for FIFO queues.
  use_name_prefix = var.use_name_prefix && !var.fifo_queue

  queue_name        = local.use_name_prefix ? null : "${var.name}${local.fifo_suffix}"
  queue_name_prefix = local.use_name_prefix ? "${var.name}-" : null
  dlq_name          = local.use_name_prefix ? null : "${var.name}-dlq${local.fifo_suffix}"
  dlq_name_prefix   = local.use_name_prefix ? "${var.name}-dlq-" : null

  use_kms = var.kms_master_key_id != null

  redrive_policy = var.create_dead_letter_queue ? jsonencode({
    deadLetterTargetArn = aws_sqs_queue.dlq[0].arn
    maxReceiveCount     = var.dead_letter_max_receive_count
  }) : var.redrive_policy
}

resource "aws_sqs_queue" "dlq" {
  count = var.create_dead_letter_queue ? 1 : 0

  name        = local.dlq_name
  name_prefix = local.dlq_name_prefix

  fifo_queue                  = var.fifo_queue
  content_based_deduplication = var.fifo_queue ? var.content_based_deduplication : null
  deduplication_scope         = var.fifo_queue ? var.deduplication_scope : null
  fifo_throughput_limit       = var.fifo_queue ? var.fifo_throughput_limit : null

  message_retention_seconds  = var.dead_letter_message_retention_seconds
  visibility_timeout_seconds = var.visibility_timeout_seconds
  max_message_size           = var.max_message_size
  receive_wait_time_seconds  = var.receive_wait_time_seconds

  sqs_managed_sse_enabled           = local.use_kms ? null : var.sqs_managed_sse_enabled
  kms_master_key_id                 = var.kms_master_key_id
  kms_data_key_reuse_period_seconds = local.use_kms ? var.kms_data_key_reuse_period_seconds : null

  tags = merge(var.tags, { Name = coalesce(local.dlq_name, "${var.name}-dlq") })
}

resource "aws_sqs_queue" "this" {
  name        = local.queue_name
  name_prefix = local.queue_name_prefix

  fifo_queue                  = var.fifo_queue
  content_based_deduplication = var.fifo_queue ? var.content_based_deduplication : null
  deduplication_scope         = var.fifo_queue ? var.deduplication_scope : null
  fifo_throughput_limit       = var.fifo_queue ? var.fifo_throughput_limit : null

  visibility_timeout_seconds = var.visibility_timeout_seconds
  message_retention_seconds  = var.message_retention_seconds
  max_message_size           = var.max_message_size
  delay_seconds              = var.delay_seconds
  receive_wait_time_seconds  = var.receive_wait_time_seconds

  sqs_managed_sse_enabled           = local.use_kms ? null : var.sqs_managed_sse_enabled
  kms_master_key_id                 = var.kms_master_key_id
  kms_data_key_reuse_period_seconds = local.use_kms ? var.kms_data_key_reuse_period_seconds : null

  redrive_policy = local.redrive_policy

  tags = merge(var.tags, { Name = coalesce(local.queue_name, var.name) })
}

resource "aws_sqs_queue_redrive_allow_policy" "dlq" {
  count = var.create_dead_letter_queue ? 1 : 0

  queue_url = aws_sqs_queue.dlq[0].id

  redrive_allow_policy = jsonencode({
    redrivePermission = "byQueue"
    sourceQueueArns   = [aws_sqs_queue.this.arn]
  })
}

data "aws_iam_policy_document" "queue" {
  count = var.create_queue_policy ? 1 : 0

  source_policy_documents = compact([var.policy_json])

  statement {
    sid       = "DenyInsecureTransport"
    effect    = "Deny"
    actions   = ["sqs:*"]
    resources = [aws_sqs_queue.this.arn]

    principals {
      type        = "*"
      identifiers = ["*"]
    }

    condition {
      test     = "Bool"
      variable = "aws:SecureTransport"
      values   = ["false"]
    }
  }

  dynamic "statement" {
    for_each = length(var.allowed_sns_topic_arns) > 0 ? [1] : []

    content {
      sid       = "AllowSnsDelivery"
      effect    = "Allow"
      actions   = ["sqs:SendMessage"]
      resources = [aws_sqs_queue.this.arn]

      principals {
        type        = "Service"
        identifiers = ["sns.amazonaws.com"]
      }

      condition {
        test     = "ArnEquals"
        variable = "aws:SourceArn"
        values   = var.allowed_sns_topic_arns
      }
    }
  }

  dynamic "statement" {
    for_each = length(var.allowed_eventbridge_rule_arns) > 0 ? [1] : []

    content {
      sid       = "AllowEventBridgeDelivery"
      effect    = "Allow"
      actions   = ["sqs:SendMessage"]
      resources = [aws_sqs_queue.this.arn]

      principals {
        type        = "Service"
        identifiers = ["events.amazonaws.com"]
      }

      condition {
        test     = "ArnEquals"
        variable = "aws:SourceArn"
        values   = var.allowed_eventbridge_rule_arns
      }
    }
  }

  dynamic "statement" {
    for_each = length(var.allowed_s3_source_arns) > 0 ? [1] : []

    content {
      sid       = "AllowS3Notifications"
      effect    = "Allow"
      actions   = ["sqs:SendMessage"]
      resources = [aws_sqs_queue.this.arn]

      principals {
        type        = "Service"
        identifiers = ["s3.amazonaws.com"]
      }

      condition {
        test     = "ArnLike"
        variable = "aws:SourceArn"
        values   = var.allowed_s3_source_arns
      }
    }
  }
}

resource "aws_sqs_queue_policy" "this" {
  count = var.create_queue_policy ? 1 : 0

  queue_url = aws_sqs_queue.this.id
  policy    = data.aws_iam_policy_document.queue[0].json
}
