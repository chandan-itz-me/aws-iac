locals {
  topic_name = var.fifo_topic ? "${var.name}.fifo" : var.name
}

resource "aws_sns_topic" "this" {
  name                        = local.topic_name
  display_name                = var.display_name
  fifo_topic                  = var.fifo_topic
  content_based_deduplication = var.fifo_topic ? var.content_based_deduplication : null
  kms_master_key_id           = var.kms_master_key_id
  delivery_policy             = var.delivery_policy
  signature_version           = var.signature_version
  tracing_config              = var.tracing_config

  http_success_feedback_role_arn    = var.http_success_feedback_role_arn
  http_success_feedback_sample_rate = var.http_success_feedback_sample_rate
  http_failure_feedback_role_arn    = var.http_failure_feedback_role_arn

  tags = merge(var.tags, { Name = local.topic_name })
}

resource "aws_sns_topic_subscription" "this" {
  for_each = var.subscriptions

  topic_arn                       = aws_sns_topic.this.arn
  protocol                        = each.value.protocol
  endpoint                        = each.value.endpoint
  endpoint_auto_confirms          = each.value.endpoint_auto_confirms
  raw_message_delivery            = each.value.raw_message_delivery
  filter_policy                   = each.value.filter_policy
  filter_policy_scope             = each.value.filter_policy_scope
  delivery_policy                 = each.value.delivery_policy
  confirmation_timeout_in_minutes = each.value.confirmation_timeout_in_minutes
  subscription_role_arn           = each.value.subscription_role_arn

  redrive_policy = try(coalesce(
    each.value.redrive_policy,
    each.value.dead_letter_queue_arn == null ? null : jsonencode({ deadLetterTargetArn = each.value.dead_letter_queue_arn })
  ), null)
}

data "aws_caller_identity" "current" {
  count = var.create_topic_policy ? 1 : 0
}

data "aws_iam_policy_document" "topic" {
  count = var.create_topic_policy ? 1 : 0

  source_policy_documents = compact([var.policy_json])

  statement {
    sid       = "DenyInsecureTransport"
    effect    = "Deny"
    actions   = ["sns:*"]
    resources = [aws_sns_topic.this.arn]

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
    for_each = var.enable_owner_account_statement ? [1] : []

    content {
      sid    = "AllowOwnerAccount"
      effect = "Allow"
      actions = [
        "sns:AddPermission",
        "sns:DeleteTopic",
        "sns:GetTopicAttributes",
        "sns:ListSubscriptionsByTopic",
        "sns:Publish",
        "sns:RemovePermission",
        "sns:SetTopicAttributes",
        "sns:Subscribe",
      ]
      resources = [aws_sns_topic.this.arn]

      principals {
        type        = "AWS"
        identifiers = ["*"]
      }

      condition {
        test     = "StringEquals"
        variable = "AWS:SourceOwner"
        values   = [data.aws_caller_identity.current[0].account_id]
      }
    }
  }

  dynamic "statement" {
    for_each = length(var.allowed_publisher_principals) > 0 ? [1] : []

    content {
      sid       = "AllowPublisherPrincipals"
      effect    = "Allow"
      actions   = ["sns:Publish"]
      resources = [aws_sns_topic.this.arn]

      principals {
        type        = "AWS"
        identifiers = var.allowed_publisher_principals
      }
    }
  }

  dynamic "statement" {
    for_each = length(var.allowed_publisher_services) > 0 ? [1] : []

    content {
      sid       = "AllowPublisherServices"
      effect    = "Allow"
      actions   = ["sns:Publish"]
      resources = [aws_sns_topic.this.arn]

      principals {
        type        = "Service"
        identifiers = var.allowed_publisher_services
      }

      dynamic "condition" {
        for_each = length(var.allowed_publisher_source_arns) > 0 ? [1] : []

        content {
          test     = "ArnLike"
          variable = "aws:SourceArn"
          values   = var.allowed_publisher_source_arns
        }
      }
    }
  }
}

resource "aws_sns_topic_policy" "this" {
  count = var.create_topic_policy ? 1 : 0

  arn    = aws_sns_topic.this.arn
  policy = data.aws_iam_policy_document.topic[0].json
}
