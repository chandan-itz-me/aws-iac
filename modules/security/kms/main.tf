data "aws_caller_identity" "current" {}

data "aws_partition" "current" {}

locals {
  account_root_arn = "arn:${data.aws_partition.current.partition}:iam::${data.aws_caller_identity.current.account_id}:root"

  administrator_actions = [
    "kms:Create*",
    "kms:Describe*",
    "kms:Enable*",
    "kms:List*",
    "kms:Put*",
    "kms:Update*",
    "kms:Revoke*",
    "kms:Disable*",
    "kms:Get*",
    "kms:Delete*",
    "kms:TagResource",
    "kms:UntagResource",
    "kms:ScheduleKeyDeletion",
    "kms:CancelKeyDeletion",
    "kms:ReplicateKey",
    "kms:RotateKeyOnDemand",
  ]

  user_actions = [
    "kms:Encrypt",
    "kms:Decrypt",
    "kms:ReEncrypt*",
    "kms:GenerateDataKey*",
    "kms:DescribeKey",
  ]

  symmetric_encryption_actions = [
    "kms:Encrypt",
    "kms:Decrypt",
    "kms:ReEncrypt*",
    "kms:GenerateDataKey",
    "kms:GenerateDataKeyWithoutPlaintext",
    "kms:DescribeKey",
  ]

  grant_actions = [
    "kms:CreateGrant",
    "kms:ListGrants",
    "kms:RevokeGrant",
  ]

  # Bare 12-digit account ids are expanded to their root user ARN.
  key_administrators             = [for p in var.key_administrators : can(regex("^[0-9]{12}$", p)) ? "arn:${data.aws_partition.current.partition}:iam::${p}:root" : p]
  key_users                      = [for p in var.key_users : can(regex("^[0-9]{12}$", p)) ? "arn:${data.aws_partition.current.partition}:iam::${p}:root" : p]
  key_service_users              = [for p in var.key_service_users : can(regex("^[0-9]{12}$", p)) ? "arn:${data.aws_partition.current.partition}:iam::${p}:root" : p]
  key_symmetric_encryption_users = [for p in var.key_symmetric_encryption_users : can(regex("^[0-9]{12}$", p)) ? "arn:${data.aws_partition.current.partition}:iam::${p}:root" : p]

  aliases = [for alias in var.aliases : startswith(alias, "alias/") ? alias : "alias/${alias}"]

  key_id  = var.create_replica ? aws_kms_replica_key.this[0].key_id : aws_kms_key.this[0].key_id
  key_arn = var.create_replica ? aws_kms_replica_key.this[0].arn : aws_kms_key.this[0].arn
}

data "aws_iam_policy_document" "this" {
  source_policy_documents = var.policy_json == null ? [] : [var.policy_json]

  statement {
    sid       = "AccountRootFullAccess"
    effect    = "Allow"
    actions   = ["kms:*"]
    resources = ["*"]

    principals {
      type        = "AWS"
      identifiers = [local.account_root_arn]
    }
  }

  dynamic "statement" {
    for_each = length(local.key_administrators) > 0 ? [1] : []

    content {
      sid       = "KeyAdministrators"
      effect    = "Allow"
      actions   = local.administrator_actions
      resources = ["*"]

      principals {
        type        = "AWS"
        identifiers = local.key_administrators
      }
    }
  }

  dynamic "statement" {
    for_each = length(local.key_users) > 0 ? [1] : []

    content {
      sid       = "KeyUsers"
      effect    = "Allow"
      actions   = local.user_actions
      resources = ["*"]

      principals {
        type        = "AWS"
        identifiers = local.key_users
      }
    }
  }

  dynamic "statement" {
    for_each = length(local.key_symmetric_encryption_users) > 0 ? [1] : []

    content {
      sid       = "KeySymmetricEncryptionUsers"
      effect    = "Allow"
      actions   = local.symmetric_encryption_actions
      resources = ["*"]

      principals {
        type        = "AWS"
        identifiers = local.key_symmetric_encryption_users
      }
    }
  }

  dynamic "statement" {
    for_each = length(local.key_service_users) > 0 ? [1] : []

    content {
      sid       = "KeyServiceUsers"
      effect    = "Allow"
      actions   = local.user_actions
      resources = ["*"]

      principals {
        type        = "AWS"
        identifiers = local.key_service_users
      }
    }
  }

  dynamic "statement" {
    for_each = length(local.key_service_users) > 0 ? [1] : []

    content {
      sid       = "KeyServiceUsersGrants"
      effect    = "Allow"
      actions   = local.grant_actions
      resources = ["*"]

      principals {
        type        = "AWS"
        identifiers = local.key_service_users
      }

      condition {
        test     = "Bool"
        variable = "kms:GrantIsForAWSResource"
        values   = ["true"]
      }
    }
  }

  dynamic "statement" {
    for_each = { for idx, principal in var.service_principals : tostring(idx) => principal }

    content {
      sid       = "ServicePrincipal${statement.key}"
      effect    = "Allow"
      actions   = statement.value.actions
      resources = ["*"]

      principals {
        type        = "Service"
        identifiers = [statement.value.name]
      }

      dynamic "condition" {
        for_each = statement.value.source_arn == null ? [] : [statement.value.source_arn]

        content {
          test     = "ArnEquals"
          variable = "aws:SourceArn"
          values   = [condition.value]
        }
      }

      dynamic "condition" {
        for_each = statement.value.via_service == null ? [] : [statement.value.via_service]

        content {
          test     = "StringEquals"
          variable = "kms:ViaService"
          values   = [condition.value]
        }
      }
    }
  }
}

resource "aws_kms_key" "this" {
  count = var.create_replica ? 0 : 1

  description                        = var.description
  key_usage                          = var.key_usage
  customer_master_key_spec           = var.customer_master_key_spec
  deletion_window_in_days            = var.deletion_window_in_days
  enable_key_rotation                = var.enable_key_rotation
  rotation_period_in_days            = var.enable_key_rotation ? var.rotation_period_in_days : null
  multi_region                       = var.multi_region
  is_enabled                         = var.is_enabled
  bypass_policy_lockout_safety_check = var.bypass_policy_lockout_safety_check
  policy                             = data.aws_iam_policy_document.this.json

  tags = merge(var.tags, { Name = var.name })
}

resource "aws_kms_replica_key" "this" {
  count = var.create_replica ? 1 : 0

  description                        = var.description
  primary_key_arn                    = var.primary_key_arn
  deletion_window_in_days            = var.deletion_window_in_days
  enabled                            = var.is_enabled
  bypass_policy_lockout_safety_check = var.bypass_policy_lockout_safety_check
  policy                             = data.aws_iam_policy_document.this.json

  tags = merge(var.tags, { Name = var.name })
}

resource "aws_kms_alias" "this" {
  for_each = toset(local.aliases)

  name          = each.value
  target_key_id = local.key_id
}

resource "aws_kms_grant" "this" {
  for_each = var.grants

  name                  = each.key
  key_id                = local.key_id
  grantee_principal     = each.value.grantee_principal
  operations            = each.value.operations
  retiring_principal    = each.value.retiring_principal
  grant_creation_tokens = each.value.grant_creation_tokens
  retire_on_delete      = each.value.retire_on_delete

  dynamic "constraints" {
    for_each = each.value.constraints == null ? [] : [each.value.constraints]

    content {
      encryption_context_equals = constraints.value.encryption_context_equals
      encryption_context_subset = constraints.value.encryption_context_subset
    }
  }
}
