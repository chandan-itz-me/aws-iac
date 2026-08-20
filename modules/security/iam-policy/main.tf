locals {
  build_policy = var.policy_json == null

  policy = local.build_policy ? data.aws_iam_policy_document.this[0].json : var.policy_json
}

data "aws_iam_policy_document" "this" {
  count = local.build_policy ? 1 : 0

  dynamic "statement" {
    for_each = var.statements

    content {
      sid           = statement.value.sid
      effect        = statement.value.effect
      actions       = length(statement.value.actions) > 0 ? statement.value.actions : null
      not_actions   = length(statement.value.not_actions) > 0 ? statement.value.not_actions : null
      resources     = length(statement.value.resources) > 0 ? statement.value.resources : null
      not_resources = length(statement.value.not_resources) > 0 ? statement.value.not_resources : null

      dynamic "principals" {
        for_each = statement.value.principals

        content {
          type        = principals.value.type
          identifiers = principals.value.identifiers
        }
      }

      dynamic "not_principals" {
        for_each = statement.value.not_principals

        content {
          type        = not_principals.value.type
          identifiers = not_principals.value.identifiers
        }
      }

      dynamic "condition" {
        for_each = statement.value.conditions

        content {
          test     = condition.value.test
          variable = condition.value.variable
          values   = condition.value.values
        }
      }
    }
  }
}

resource "aws_iam_policy" "this" {
  name        = var.use_name_prefix ? null : var.name
  name_prefix = var.use_name_prefix ? "${var.name}-" : null
  path        = var.path
  description = var.description
  policy      = local.policy

  tags = merge(var.tags, { Name = var.name })
}

resource "aws_iam_role_policy_attachment" "this" {
  for_each = toset(var.role_names)

  role       = each.value
  policy_arn = aws_iam_policy.this.arn
}

resource "aws_iam_user_policy_attachment" "this" {
  for_each = toset(var.user_names)

  user       = each.value
  policy_arn = aws_iam_policy.this.arn
}

resource "aws_iam_group_policy_attachment" "this" {
  for_each = toset(var.group_names)

  group      = each.value
  policy_arn = aws_iam_policy.this.arn
}
