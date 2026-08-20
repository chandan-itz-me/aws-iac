data "aws_partition" "current" {}

locals {
  has_secret_string = nonsensitive(var.secret_string != null)
  has_secret_map    = nonsensitive(var.secret_map != null)

  create_version = var.generate_secret_string || local.has_secret_string || local.has_secret_map

  secret_payload = var.generate_secret_string ? jsonencode({ (var.generated_secret_key) = random_password.this[0].result }) : (
    local.has_secret_string ? var.secret_string : (
      local.has_secret_map ? jsonencode(var.secret_map) : null
    )
  )

  # Bare 12-digit account ids are expanded to their root user ARN.
  policy_principals = [
    for principal in var.policy_principals :
    can(regex("^[0-9]{12}$", principal)) ? "arn:${data.aws_partition.current.partition}:iam::${principal}:root" : principal
  ]

  create_policy = var.policy_json != null || length(local.policy_principals) > 0
}

resource "random_password" "this" {
  count = var.generate_secret_string ? 1 : 0

  length           = var.generated_secret_length
  override_special = var.generated_secret_override_special
  min_upper        = var.generated_secret_min_upper
  min_lower        = var.generated_secret_min_lower
  min_numeric      = var.generated_secret_min_numeric
  min_special      = var.generated_secret_min_special
}

resource "aws_secretsmanager_secret" "this" {
  name                           = var.use_name_prefix ? null : var.name
  name_prefix                    = var.use_name_prefix ? "${var.name}-" : null
  description                    = var.description
  kms_key_id                     = var.kms_key_id
  recovery_window_in_days        = var.recovery_window_in_days
  force_overwrite_replica_secret = var.force_overwrite_replica_secret

  dynamic "replica" {
    for_each = var.replicas

    content {
      region     = replica.value.region
      kms_key_id = replica.value.kms_key_id
    }
  }

  tags = merge(var.tags, { Name = var.name })
}

resource "aws_secretsmanager_secret_version" "this" {
  count = local.create_version && !var.ignore_secret_changes ? 1 : 0

  secret_id     = aws_secretsmanager_secret.this.id
  secret_string = local.secret_payload
}

resource "aws_secretsmanager_secret_version" "ignore_changes" {
  count = local.create_version && var.ignore_secret_changes ? 1 : 0

  secret_id     = aws_secretsmanager_secret.this.id
  secret_string = local.secret_payload

  lifecycle {
    ignore_changes = [secret_string]
  }
}

data "aws_iam_policy_document" "this" {
  count = local.create_policy ? 1 : 0

  source_policy_documents = var.policy_json == null ? [] : [var.policy_json]

  dynamic "statement" {
    for_each = length(local.policy_principals) > 0 ? [1] : []

    content {
      sid       = "AllowSecretAccess"
      effect    = "Allow"
      actions   = var.policy_actions
      resources = ["*"]

      principals {
        type        = "AWS"
        identifiers = local.policy_principals
      }
    }
  }
}

resource "aws_secretsmanager_secret_policy" "this" {
  count = local.create_policy ? 1 : 0

  secret_arn          = aws_secretsmanager_secret.this.arn
  policy              = data.aws_iam_policy_document.this[0].json
  block_public_policy = var.block_public_policy
}

resource "aws_secretsmanager_secret_rotation" "this" {
  count = var.enable_rotation ? 1 : 0

  secret_id           = aws_secretsmanager_secret.this.id
  rotation_lambda_arn = var.rotation_lambda_arn
  rotate_immediately  = var.rotate_immediately

  rotation_rules {
    automatically_after_days = var.rotation_rules.automatically_after_days
    schedule_expression      = var.rotation_rules.schedule_expression
    duration                 = var.rotation_rules.duration
  }
}
