data "aws_partition" "current" {}

locals {
  # Bare 12-digit account ids are expanded to their root user ARN.
  trusted_aws_principals = [
    for principal in var.trusted_aws_principals :
    can(regex("^[0-9]{12}$", principal)) ? "arn:${data.aws_partition.current.partition}:iam::${principal}:root" : principal
  ]

  oidc_provider_url = var.oidc_trust == null ? null : join("/", slice(
    split("/", var.oidc_trust.provider_arn),
    1,
    length(split("/", var.oidc_trust.provider_arn))
  ))

  build_assume_role_policy = var.assume_role_policy_json == null

  assume_role_policy = local.build_assume_role_policy ? data.aws_iam_policy_document.assume_role[0].json : var.assume_role_policy_json
}

data "aws_iam_policy_document" "assume_role" {
  count = local.build_assume_role_policy ? 1 : 0

  dynamic "statement" {
    for_each = length(var.trusted_service_principals) > 0 ? [1] : []

    content {
      sid     = "TrustedServicePrincipals"
      effect  = "Allow"
      actions = var.assume_role_actions

      principals {
        type        = "Service"
        identifiers = var.trusted_service_principals
      }

      dynamic "condition" {
        for_each = var.assume_role_conditions

        content {
          test     = condition.value.test
          variable = condition.value.variable
          values   = condition.value.values
        }
      }
    }
  }

  dynamic "statement" {
    for_each = length(local.trusted_aws_principals) > 0 ? [1] : []

    content {
      sid     = "TrustedAwsPrincipals"
      effect  = "Allow"
      actions = var.assume_role_actions

      principals {
        type        = "AWS"
        identifiers = local.trusted_aws_principals
      }

      dynamic "condition" {
        for_each = var.assume_role_conditions

        content {
          test     = condition.value.test
          variable = condition.value.variable
          values   = condition.value.values
        }
      }
    }
  }

  dynamic "statement" {
    for_each = length(var.trusted_federated_principals) > 0 ? [1] : []

    content {
      sid     = "TrustedFederatedPrincipals"
      effect  = "Allow"
      actions = var.assume_role_federated_actions

      principals {
        type        = "Federated"
        identifiers = var.trusted_federated_principals
      }

      dynamic "condition" {
        for_each = var.assume_role_conditions

        content {
          test     = condition.value.test
          variable = condition.value.variable
          values   = condition.value.values
        }
      }
    }
  }

  dynamic "statement" {
    for_each = var.oidc_trust == null ? [] : [var.oidc_trust]

    content {
      sid     = "TrustedOidcProvider"
      effect  = "Allow"
      actions = ["sts:AssumeRoleWithWebIdentity"]

      principals {
        type        = "Federated"
        identifiers = [statement.value.provider_arn]
      }

      dynamic "condition" {
        for_each = length(statement.value.audiences) > 0 ? [1] : []

        content {
          test     = "StringEquals"
          variable = "${local.oidc_provider_url}:aud"
          values   = statement.value.audiences
        }
      }

      dynamic "condition" {
        for_each = length(statement.value.subjects) > 0 ? [1] : []

        content {
          test     = statement.value.condition_test
          variable = "${local.oidc_provider_url}:sub"
          values   = statement.value.subjects
        }
      }

      dynamic "condition" {
        for_each = var.assume_role_conditions

        content {
          test     = condition.value.test
          variable = condition.value.variable
          values   = condition.value.values
        }
      }
    }
  }
}

resource "aws_iam_role" "this" {
  name        = var.use_name_prefix ? null : var.name
  name_prefix = var.use_name_prefix ? "${var.name}-" : null
  path        = var.path
  description = var.description

  assume_role_policy    = local.assume_role_policy
  max_session_duration  = var.max_session_duration
  permissions_boundary  = var.permissions_boundary
  force_detach_policies = var.force_detach_policies

  tags = merge(var.tags, { Name = var.name })
}

resource "aws_iam_role_policy_attachment" "managed" {
  for_each = toset(var.managed_policy_arns)

  role       = aws_iam_role.this.name
  policy_arn = each.value
}

resource "aws_iam_role_policy" "inline" {
  for_each = var.inline_policies

  name   = each.key
  role   = aws_iam_role.this.id
  policy = each.value
}

resource "aws_iam_instance_profile" "this" {
  count = var.create_instance_profile ? 1 : 0

  name        = var.use_name_prefix ? null : var.name
  name_prefix = var.use_name_prefix ? "${var.name}-" : null
  path        = var.path
  role        = aws_iam_role.this.name

  tags = merge(var.tags, { Name = var.name })
}
