locals {
  ec2_capacity_provider_names = [for k, v in aws_ecs_capacity_provider.this : v.name]
  capacity_providers          = concat(var.fargate_capacity_providers, local.ec2_capacity_provider_names)

  execute_command_log_group = var.create_log_group ? aws_cloudwatch_log_group.this[0].name : var.execute_command_log_group_name
}

resource "aws_cloudwatch_log_group" "this" {
  count = var.create_log_group ? 1 : 0

  name              = "/aws/ecs/${var.name}"
  retention_in_days = var.log_retention_in_days
  kms_key_id        = var.log_kms_key_arn

  tags = merge(var.tags, { Name = "/aws/ecs/${var.name}" })
}

resource "aws_ecs_cluster" "this" {
  name = var.name

  setting {
    name  = "containerInsights"
    value = var.container_insights
  }

  dynamic "configuration" {
    for_each = var.enable_execute_command_configuration ? [1] : []

    content {
      execute_command_configuration {
        kms_key_id = var.execute_command_kms_key_id
        logging    = var.execute_command_logging

        dynamic "log_configuration" {
          for_each = var.execute_command_logging == "OVERRIDE" ? [1] : []

          content {
            cloud_watch_encryption_enabled = var.execute_command_cloudwatch_encryption_enabled
            cloud_watch_log_group_name     = local.execute_command_log_group
            s3_bucket_name                 = var.execute_command_s3_bucket_name
            s3_key_prefix                  = var.execute_command_s3_key_prefix
            s3_bucket_encryption_enabled   = var.execute_command_s3_encryption_enabled
          }
        }
      }
    }
  }

  dynamic "service_connect_defaults" {
    for_each = var.service_connect_namespace_arn != null ? [1] : []

    content {
      namespace = var.service_connect_namespace_arn
    }
  }

  tags = merge(var.tags, { Name = var.name })
}

resource "aws_ecs_capacity_provider" "this" {
  for_each = var.ec2_capacity_providers

  name = "${var.name}-${each.key}"

  auto_scaling_group_provider {
    auto_scaling_group_arn         = each.value.auto_scaling_group_arn
    managed_termination_protection = each.value.managed_termination_protection
    managed_draining               = each.value.managed_draining

    managed_scaling {
      status                    = each.value.managed_scaling_status
      target_capacity           = each.value.target_capacity
      minimum_scaling_step_size = each.value.minimum_scaling_step_size
      maximum_scaling_step_size = each.value.maximum_scaling_step_size
      instance_warmup_period    = each.value.instance_warmup_period
    }
  }

  tags = merge(var.tags, { Name = "${var.name}-${each.key}" })
}

resource "aws_ecs_cluster_capacity_providers" "this" {
  cluster_name       = aws_ecs_cluster.this.name
  capacity_providers = local.capacity_providers

  dynamic "default_capacity_provider_strategy" {
    for_each = var.default_capacity_provider_strategy

    content {
      capacity_provider = default_capacity_provider_strategy.value.capacity_provider
      weight            = default_capacity_provider_strategy.value.weight
      base              = default_capacity_provider_strategy.value.base
    }
  }
}
