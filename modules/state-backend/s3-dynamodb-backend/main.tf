data "aws_region" "current" {}

locals {
  region = data.aws_region.current.name

  kms_key_arn = var.create_kms_key ? aws_kms_key.this[0].arn : var.kms_key_arn

  state_key_pattern = var.state_key_prefix == null ? "*" : "${var.state_key_prefix}/*"
}

resource "aws_kms_key" "this" {
  count = var.create_kms_key ? 1 : 0

  description             = "Encryption key for the ${var.name} Terraform state backend."
  enable_key_rotation     = true
  deletion_window_in_days = 30

  tags = merge(var.tags, { Name = var.name })
}

resource "aws_kms_alias" "this" {
  count = var.create_kms_key ? 1 : 0

  name          = coalesce(var.kms_alias_name, "alias/${var.name}-tfstate")
  target_key_id = aws_kms_key.this[0].key_id
}

resource "aws_s3_bucket" "state" {
  bucket        = var.bucket_name
  bucket_prefix = var.bucket_name == null ? coalesce(var.bucket_prefix, "${var.name}-tfstate-") : null
  force_destroy = var.force_destroy

  object_lock_enabled = var.object_lock_enabled

  tags = merge(var.tags, { Name = var.name })
}

resource "aws_s3_bucket_versioning" "state" {
  bucket = aws_s3_bucket.state.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_public_access_block" "state" {
  bucket = aws_s3_bucket.state.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_ownership_controls" "state" {
  bucket = aws_s3_bucket.state.id

  rule {
    object_ownership = "BucketOwnerEnforced"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "state" {
  bucket = aws_s3_bucket.state.id

  rule {
    bucket_key_enabled = var.sse_algorithm == "aws:kms"

    apply_server_side_encryption_by_default {
      sse_algorithm     = var.sse_algorithm
      kms_master_key_id = var.sse_algorithm == "aws:kms" ? local.kms_key_arn : null
    }
  }
}

resource "aws_s3_bucket_lifecycle_configuration" "state" {
  bucket = aws_s3_bucket.state.id

  rule {
    id     = "expire-noncurrent-state-versions"
    status = "Enabled"

    filter {}

    noncurrent_version_expiration {
      noncurrent_days = var.noncurrent_version_expiration_days
    }

    abort_incomplete_multipart_upload {
      days_after_initiation = 7
    }
  }

  depends_on = [aws_s3_bucket_versioning.state]
}

resource "aws_s3_bucket_logging" "state" {
  count = var.logging_target_bucket == null ? 0 : 1

  bucket        = aws_s3_bucket.state.id
  target_bucket = var.logging_target_bucket
  target_prefix = var.logging_target_prefix
}

resource "aws_s3_bucket_object_lock_configuration" "state" {
  count = var.object_lock_enabled && var.object_lock_mode != null ? 1 : 0

  bucket = aws_s3_bucket.state.id

  rule {
    default_retention {
      mode  = var.object_lock_mode
      days  = var.object_lock_days
      years = var.object_lock_years
    }
  }

  depends_on = [aws_s3_bucket_versioning.state]
}

data "aws_iam_policy_document" "state" {
  source_policy_documents = var.additional_bucket_policy_json == null ? [] : [var.additional_bucket_policy_json]

  statement {
    sid     = "DenyInsecureTransport"
    effect  = "Deny"
    actions = ["s3:*"]

    resources = [
      aws_s3_bucket.state.arn,
      "${aws_s3_bucket.state.arn}/*",
    ]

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

  statement {
    sid       = "DenyBucketDeletion"
    effect    = "Deny"
    actions   = ["s3:DeleteBucket"]
    resources = [aws_s3_bucket.state.arn]

    principals {
      type        = "*"
      identifiers = ["*"]
    }
  }

  statement {
    sid       = "DenyUnencryptedObjectUploads"
    effect    = "Deny"
    actions   = ["s3:PutObject"]
    resources = ["${aws_s3_bucket.state.arn}/*"]

    principals {
      type        = "*"
      identifiers = ["*"]
    }

    condition {
      test     = "StringNotEquals"
      variable = "s3:x-amz-server-side-encryption"
      values   = [var.sse_algorithm]
    }
  }
}

resource "aws_s3_bucket_policy" "state" {
  bucket = aws_s3_bucket.state.id
  policy = data.aws_iam_policy_document.state.json
}

resource "aws_dynamodb_table" "lock" {
  count = var.create_dynamodb_table ? 1 : 0

  name                        = coalesce(var.dynamodb_table_name, "${var.name}-tflock")
  billing_mode                = var.dynamodb_billing_mode
  hash_key                    = "LockID"
  read_capacity               = var.dynamodb_billing_mode == "PROVISIONED" ? var.dynamodb_read_capacity : null
  write_capacity              = var.dynamodb_billing_mode == "PROVISIONED" ? var.dynamodb_write_capacity : null
  deletion_protection_enabled = var.dynamodb_deletion_protection_enabled

  attribute {
    name = "LockID"
    type = "S"
  }

  server_side_encryption {
    enabled     = true
    kms_key_arn = local.kms_key_arn
  }

  point_in_time_recovery {
    enabled = var.point_in_time_recovery_enabled
  }

  tags = merge(var.tags, { Name = coalesce(var.dynamodb_table_name, "${var.name}-tflock") })
}

data "aws_iam_policy_document" "runner" {
  count = var.create_runner_policy ? 1 : 0

  statement {
    sid       = "StateBucketList"
    effect    = "Allow"
    actions   = ["s3:ListBucket", "s3:GetBucketVersioning"]
    resources = [aws_s3_bucket.state.arn]
  }

  statement {
    sid       = "StateObjectAccess"
    effect    = "Allow"
    actions   = ["s3:GetObject", "s3:PutObject", "s3:DeleteObject"]
    resources = ["${aws_s3_bucket.state.arn}/${local.state_key_pattern}"]
  }

  dynamic "statement" {
    for_each = var.create_dynamodb_table ? [1] : []

    content {
      sid    = "StateLockTable"
      effect = "Allow"

      actions = [
        "dynamodb:GetItem",
        "dynamodb:PutItem",
        "dynamodb:DeleteItem",
        "dynamodb:DescribeTable",
      ]

      resources = [aws_dynamodb_table.lock[0].arn]
    }
  }

  dynamic "statement" {
    for_each = local.kms_key_arn == null ? [] : [local.kms_key_arn]

    content {
      sid    = "StateKeyUsage"
      effect = "Allow"

      actions = [
        "kms:Encrypt",
        "kms:Decrypt",
        "kms:GenerateDataKey",
        "kms:DescribeKey",
      ]

      resources = [statement.value]
    }
  }
}

resource "aws_iam_policy" "runner" {
  count = var.create_runner_policy ? 1 : 0

  name        = coalesce(var.runner_policy_name, "${var.name}-tfstate-runner")
  description = "Permissions required by a Terraform runner to use the ${var.name} state backend."
  policy      = data.aws_iam_policy_document.runner[0].json

  tags = merge(var.tags, { Name = coalesce(var.runner_policy_name, "${var.name}-tfstate-runner") })
}
