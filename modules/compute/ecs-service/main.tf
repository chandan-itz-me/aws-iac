data "aws_region" "current" {}
data "aws_partition" "current" {}

locals {
  family         = coalesce(var.family, var.name)
  log_group_name = var.create_log_group ? aws_cloudwatch_log_group.this[0].name : var.log_group_name

  execution_role_arn = var.create_execution_role ? aws_iam_role.execution[0].arn : var.execution_role_arn
  task_role_arn      = var.create_task_role ? aws_iam_role.task[0].arn : var.task_role_arn

  container_definitions = [
    for key, container in var.container_definitions : merge(
      {
        name                   = coalesce(container.name, key)
        image                  = container.image
        essential              = container.essential
        readonlyRootFilesystem = container.readonly_root_filesystem
        environment            = [for k, v in container.environment : { name = k, value = v }]
        secrets                = [for k, v in container.secrets : { name = k, valueFrom = v }]
        mountPoints            = container.mount_points
        portMappings = [
          for port in container.port_mappings : merge(
            { containerPort = port.containerPort, protocol = port.protocol },
            port.hostPort != null ? { hostPort = port.hostPort } : {},
            port.name != null ? { name = port.name } : {},
            port.appProtocol != null ? { appProtocol = port.appProtocol } : {},
          )
        ]
        logConfiguration = container.log_configuration != null ? {
          logDriver     = container.log_configuration.logDriver
          options       = container.log_configuration.options
          secretOptions = [for k, v in container.log_configuration.secretOptions : { name = k, valueFrom = v }]
          } : {
          logDriver = "awslogs"
          options = {
            "awslogs-group"         = local.log_group_name
            "awslogs-region"        = data.aws_region.current.name
            "awslogs-stream-prefix" = coalesce(container.name, key)
          }
        }
      },
      container.cpu != null ? { cpu = container.cpu } : {},
      container.memory != null ? { memory = container.memory } : {},
      container.memory_reservation != null ? { memoryReservation = container.memory_reservation } : {},
      container.command != null ? { command = container.command } : {},
      container.entrypoint != null ? { entryPoint = container.entrypoint } : {},
      container.working_directory != null ? { workingDirectory = container.working_directory } : {},
      container.user != null ? { user = container.user } : {},
      container.health_check != null ? {
        healthCheck = merge(
          {
            command  = container.health_check.command
            interval = container.health_check.interval
            timeout  = container.health_check.timeout
            retries  = container.health_check.retries
          },
          container.health_check.startPeriod != null ? { startPeriod = container.health_check.startPeriod } : {},
        )
      } : {},
    )
  ]
}

resource "aws_cloudwatch_log_group" "this" {
  count = var.create_log_group ? 1 : 0

  name              = "/aws/ecs/${var.name}"
  retention_in_days = var.log_retention_in_days
  kms_key_id        = var.log_kms_key_arn

  tags = merge(var.tags, { Name = "/aws/ecs/${var.name}" })
}

resource "aws_iam_role" "execution" {
  count = var.create_execution_role ? 1 : 0

  name = "${var.name}-execution"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Action    = "sts:AssumeRole"
      Principal = { Service = "ecs-tasks.amazonaws.com" }
    }]
  })

  tags = merge(var.tags, { Name = "${var.name}-execution" })
}

resource "aws_iam_role_policy_attachment" "execution" {
  for_each = var.create_execution_role ? toset(concat(
    ["arn:${data.aws_partition.current.partition}:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy"],
    var.execution_role_policy_arns,
  )) : toset([])

  role       = aws_iam_role.execution[0].name
  policy_arn = each.value
}

resource "aws_iam_role" "task" {
  count = var.create_task_role ? 1 : 0

  name = "${var.name}-task"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Action    = "sts:AssumeRole"
      Principal = { Service = "ecs-tasks.amazonaws.com" }
    }]
  })

  tags = merge(var.tags, { Name = "${var.name}-task" })
}

resource "aws_iam_role_policy_attachment" "task" {
  for_each = var.create_task_role ? toset(var.task_role_policy_arns) : toset([])

  role       = aws_iam_role.task[0].name
  policy_arn = each.value
}

resource "aws_iam_role_policy" "task_inline" {
  count = var.create_task_role && var.task_role_inline_policy_json != null ? 1 : 0

  name   = "${var.name}-task-inline"
  role   = aws_iam_role.task[0].id
  policy = var.task_role_inline_policy_json
}

resource "aws_ecs_task_definition" "this" {
  family                   = local.family
  cpu                      = var.cpu
  memory                   = var.memory
  network_mode             = var.network_mode
  requires_compatibilities = var.requires_compatibilities
  execution_role_arn       = local.execution_role_arn
  task_role_arn            = local.task_role_arn
  container_definitions    = jsonencode(local.container_definitions)

  dynamic "runtime_platform" {
    for_each = var.runtime_platform != null ? [var.runtime_platform] : []

    content {
      cpu_architecture        = runtime_platform.value.cpu_architecture
      operating_system_family = runtime_platform.value.operating_system_family
    }
  }

  dynamic "volume" {
    for_each = var.volumes

    content {
      name                = volume.key
      host_path           = volume.value.host_path
      configure_at_launch = volume.value.configure_at_launch

      dynamic "efs_volume_configuration" {
        for_each = volume.value.efs != null ? [volume.value.efs] : []

        content {
          file_system_id          = efs_volume_configuration.value.file_system_id
          root_directory          = efs_volume_configuration.value.root_directory
          transit_encryption      = efs_volume_configuration.value.transit_encryption
          transit_encryption_port = efs_volume_configuration.value.transit_encryption_port

          dynamic "authorization_config" {
            for_each = efs_volume_configuration.value.access_point_id != null ? [1] : []

            content {
              access_point_id = efs_volume_configuration.value.access_point_id
              iam             = efs_volume_configuration.value.iam
            }
          }
        }
      }
    }
  }

  tags = merge(var.tags, { Name = local.family })
}

resource "aws_ecs_service" "this" {
  name            = var.name
  cluster         = var.cluster_arn
  task_definition = aws_ecs_task_definition.this.arn
  desired_count   = var.desired_count

  launch_type      = length(var.capacity_provider_strategy) == 0 ? var.launch_type : null
  platform_version = var.platform_version

  scheduling_strategy    = var.scheduling_strategy
  enable_execute_command = var.enable_execute_command
  propagate_tags         = var.propagate_tags
  wait_for_steady_state  = var.wait_for_steady_state
  force_new_deployment   = var.force_new_deployment

  deployment_minimum_healthy_percent = var.deployment_minimum_healthy_percent
  deployment_maximum_percent         = var.deployment_maximum_percent
  health_check_grace_period_seconds  = length(var.load_balancers) > 0 ? var.health_check_grace_period_seconds : null

  deployment_circuit_breaker {
    enable   = var.deployment_circuit_breaker_enabled
    rollback = var.deployment_circuit_breaker_rollback
  }

  dynamic "capacity_provider_strategy" {
    for_each = var.capacity_provider_strategy

    content {
      capacity_provider = capacity_provider_strategy.value.capacity_provider
      weight            = capacity_provider_strategy.value.weight
      base              = capacity_provider_strategy.value.base
    }
  }

  dynamic "network_configuration" {
    for_each = var.network_mode == "awsvpc" ? [1] : []

    content {
      subnets          = var.subnet_ids
      security_groups  = var.security_group_ids
      assign_public_ip = var.assign_public_ip
    }
  }

  dynamic "load_balancer" {
    for_each = var.load_balancers

    content {
      target_group_arn = load_balancer.value.target_group_arn
      container_name   = load_balancer.value.container_name
      container_port   = load_balancer.value.container_port
    }
  }

  dynamic "service_registries" {
    for_each = var.service_registry != null ? [var.service_registry] : []

    content {
      registry_arn   = service_registries.value.registry_arn
      port           = service_registries.value.port
      container_name = service_registries.value.container_name
      container_port = service_registries.value.container_port
    }
  }

  dynamic "ordered_placement_strategy" {
    for_each = var.ordered_placement_strategy

    content {
      type  = ordered_placement_strategy.value.type
      field = ordered_placement_strategy.value.field
    }
  }

  tags = merge(var.tags, { Name = var.name })
}

resource "aws_appautoscaling_target" "this" {
  count = var.enable_autoscaling ? 1 : 0

  service_namespace  = "ecs"
  scalable_dimension = "ecs:service:DesiredCount"
  resource_id        = "service/${var.cluster_name}/${aws_ecs_service.this.name}"
  min_capacity       = var.autoscaling_min_capacity
  max_capacity       = var.autoscaling_max_capacity
}

resource "aws_appautoscaling_policy" "this" {
  for_each = var.enable_autoscaling ? var.autoscaling_policies : {}

  name               = "${var.name}-${each.key}"
  policy_type        = each.value.policy_type
  service_namespace  = aws_appautoscaling_target.this[0].service_namespace
  scalable_dimension = aws_appautoscaling_target.this[0].scalable_dimension
  resource_id        = aws_appautoscaling_target.this[0].resource_id

  dynamic "target_tracking_scaling_policy_configuration" {
    for_each = each.value.target_tracking != null ? [each.value.target_tracking] : []

    content {
      target_value       = target_tracking_scaling_policy_configuration.value.target_value
      scale_in_cooldown  = target_tracking_scaling_policy_configuration.value.scale_in_cooldown
      scale_out_cooldown = target_tracking_scaling_policy_configuration.value.scale_out_cooldown
      disable_scale_in   = target_tracking_scaling_policy_configuration.value.disable_scale_in

      predefined_metric_specification {
        predefined_metric_type = target_tracking_scaling_policy_configuration.value.predefined_metric_type
        resource_label         = target_tracking_scaling_policy_configuration.value.resource_label
      }
    }
  }

  dynamic "step_scaling_policy_configuration" {
    for_each = length(each.value.step_adjustments) > 0 ? [1] : []

    content {
      adjustment_type         = each.value.adjustment_type
      cooldown                = each.value.cooldown
      metric_aggregation_type = each.value.metric_aggregation_type

      dynamic "step_adjustment" {
        for_each = each.value.step_adjustments

        content {
          scaling_adjustment          = step_adjustment.value.scaling_adjustment
          metric_interval_lower_bound = step_adjustment.value.metric_interval_lower_bound
          metric_interval_upper_bound = step_adjustment.value.metric_interval_upper_bound
        }
      }
    }
  }
}
