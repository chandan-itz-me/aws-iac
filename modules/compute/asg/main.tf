locals {
  asg_tags = merge(var.tags, { Name = var.name })
}

resource "aws_launch_template" "this" {
  name_prefix   = "${var.name}-"
  description   = var.launch_template_description
  image_id      = var.ami
  instance_type = var.instance_requirements == null ? var.instance_type : null
  key_name      = var.key_name
  user_data     = var.user_data != null ? base64encode(var.user_data) : null
  ebs_optimized = var.ebs_optimized

  vpc_security_group_ids = var.vpc_security_group_ids

  update_default_version = true

  dynamic "iam_instance_profile" {
    for_each = var.iam_instance_profile_name != null || var.iam_instance_profile_arn != null ? [1] : []

    content {
      name = var.iam_instance_profile_name
      arn  = var.iam_instance_profile_arn
    }
  }

  dynamic "instance_requirements" {
    for_each = var.instance_requirements != null ? [var.instance_requirements] : []

    content {
      allowed_instance_types                      = instance_requirements.value.allowed_instance_types
      excluded_instance_types                     = instance_requirements.value.excluded_instance_types
      cpu_manufacturers                           = instance_requirements.value.cpu_manufacturers
      instance_generations                        = instance_requirements.value.instance_generations
      burstable_performance                       = instance_requirements.value.burstable_performance
      spot_max_price_percentage_over_lowest_price = instance_requirements.value.spot_max_price_percentage_over_lowest_price

      vcpu_count {
        min = instance_requirements.value.vcpu_count.min
        max = instance_requirements.value.vcpu_count.max
      }

      memory_mib {
        min = instance_requirements.value.memory_mib.min
        max = instance_requirements.value.memory_mib.max
      }
    }
  }

  dynamic "block_device_mappings" {
    for_each = var.block_device_mappings

    content {
      device_name  = block_device_mappings.value.device_name
      virtual_name = block_device_mappings.value.virtual_name
      no_device    = block_device_mappings.value.no_device

      ebs {
        volume_size           = block_device_mappings.value.ebs.volume_size
        volume_type           = block_device_mappings.value.ebs.volume_type
        iops                  = block_device_mappings.value.ebs.iops
        throughput            = block_device_mappings.value.ebs.throughput
        encrypted             = block_device_mappings.value.ebs.encrypted
        kms_key_id            = block_device_mappings.value.ebs.kms_key_id
        snapshot_id           = block_device_mappings.value.ebs.snapshot_id
        delete_on_termination = block_device_mappings.value.ebs.delete_on_termination
      }
    }
  }

  metadata_options {
    http_endpoint               = var.metadata_options.http_endpoint
    http_tokens                 = var.metadata_options.http_tokens
    http_put_response_hop_limit = var.metadata_options.http_put_response_hop_limit
    http_protocol_ipv6          = var.metadata_options.http_protocol_ipv6
    instance_metadata_tags      = var.metadata_options.instance_metadata_tags
  }

  monitoring {
    enabled = var.enable_detailed_monitoring
  }

  dynamic "placement" {
    for_each = var.placement_group != null ? [1] : []

    content {
      group_name = var.placement_group
    }
  }

  dynamic "tag_specifications" {
    for_each = toset(var.tag_specification_resource_types)

    content {
      resource_type = tag_specifications.value
      tags          = local.asg_tags
    }
  }

  tags = local.asg_tags

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_autoscaling_group" "this" {
  name_prefix = "${var.name}-"

  min_size         = var.min_size
  max_size         = var.max_size
  desired_capacity = var.desired_capacity

  vpc_zone_identifier = var.subnet_ids
  target_group_arns   = var.target_group_arns

  health_check_type         = var.health_check_type
  health_check_grace_period = var.health_check_grace_period

  capacity_rebalance      = var.capacity_rebalance
  default_cooldown        = var.default_cooldown
  default_instance_warmup = var.default_instance_warmup
  termination_policies    = var.termination_policies
  protect_from_scale_in   = var.protect_from_scale_in
  max_instance_lifetime   = var.max_instance_lifetime
  metrics_granularity     = "1Minute"
  enabled_metrics         = var.enabled_metrics
  suspended_processes     = var.suspended_processes

  wait_for_capacity_timeout = var.wait_for_capacity_timeout
  min_elb_capacity          = var.min_elb_capacity

  dynamic "launch_template" {
    for_each = var.mixed_instances_policy == null ? [1] : []

    content {
      id      = aws_launch_template.this.id
      version = var.launch_template_version
    }
  }

  dynamic "mixed_instances_policy" {
    for_each = var.mixed_instances_policy != null ? [var.mixed_instances_policy] : []

    content {
      dynamic "instances_distribution" {
        for_each = mixed_instances_policy.value.instances_distribution != null ? [mixed_instances_policy.value.instances_distribution] : []

        content {
          on_demand_allocation_strategy            = instances_distribution.value.on_demand_allocation_strategy
          on_demand_base_capacity                  = instances_distribution.value.on_demand_base_capacity
          on_demand_percentage_above_base_capacity = instances_distribution.value.on_demand_percentage_above_base_capacity
          spot_allocation_strategy                 = instances_distribution.value.spot_allocation_strategy
          spot_instance_pools                      = instances_distribution.value.spot_instance_pools
          spot_max_price                           = instances_distribution.value.spot_max_price
        }
      }

      launch_template {
        launch_template_specification {
          launch_template_id = aws_launch_template.this.id
          version            = var.launch_template_version
        }

        dynamic "override" {
          for_each = mixed_instances_policy.value.overrides

          content {
            instance_type     = override.value.instance_type
            weighted_capacity = override.value.weighted_capacity
          }
        }
      }
    }
  }

  dynamic "instance_refresh" {
    for_each = var.enable_instance_refresh ? [var.instance_refresh] : []

    content {
      strategy = instance_refresh.value.strategy
      triggers = instance_refresh.value.triggers

      preferences {
        min_healthy_percentage = instance_refresh.value.min_healthy_percentage
        max_healthy_percentage = instance_refresh.value.max_healthy_percentage
        instance_warmup        = instance_refresh.value.instance_warmup
        checkpoint_percentages = instance_refresh.value.checkpoint_percentages
        checkpoint_delay       = instance_refresh.value.checkpoint_delay
        skip_matching          = instance_refresh.value.skip_matching
      }
    }
  }

  dynamic "warm_pool" {
    for_each = var.warm_pool != null ? [var.warm_pool] : []

    content {
      pool_state                  = warm_pool.value.pool_state
      min_size                    = warm_pool.value.min_size
      max_group_prepared_capacity = warm_pool.value.max_group_prepared_capacity

      dynamic "instance_reuse_policy" {
        for_each = warm_pool.value.reuse_on_scale_in != null ? [1] : []

        content {
          reuse_on_scale_in = warm_pool.value.reuse_on_scale_in
        }
      }
    }
  }

  dynamic "tag" {
    for_each = local.asg_tags

    content {
      key                 = tag.key
      value               = tag.value
      propagate_at_launch = true
    }
  }

  lifecycle {
    create_before_destroy = true
    ignore_changes        = [desired_capacity]
  }
}

resource "aws_autoscaling_policy" "this" {
  for_each = var.scaling_policies

  name                      = "${var.name}-${each.key}"
  autoscaling_group_name    = aws_autoscaling_group.this.name
  policy_type               = each.value.policy_type
  adjustment_type           = each.value.adjustment_type
  cooldown                  = each.value.cooldown
  estimated_instance_warmup = each.value.estimated_instance_warmup
  metric_aggregation_type   = each.value.metric_aggregation_type

  dynamic "target_tracking_configuration" {
    for_each = each.value.target_tracking != null ? [each.value.target_tracking] : []

    content {
      target_value     = target_tracking_configuration.value.target_value
      disable_scale_in = target_tracking_configuration.value.disable_scale_in

      dynamic "predefined_metric_specification" {
        for_each = target_tracking_configuration.value.predefined_metric_type != null ? [1] : []

        content {
          predefined_metric_type = target_tracking_configuration.value.predefined_metric_type
          resource_label         = target_tracking_configuration.value.resource_label
        }
      }

      dynamic "customized_metric_specification" {
        for_each = target_tracking_configuration.value.customized_metric != null ? [target_tracking_configuration.value.customized_metric] : []

        content {
          metric_name = customized_metric_specification.value.metric_name
          namespace   = customized_metric_specification.value.namespace
          statistic   = customized_metric_specification.value.statistic
          unit        = customized_metric_specification.value.unit

          dynamic "metric_dimension" {
            for_each = customized_metric_specification.value.metric_dimensions

            content {
              name  = metric_dimension.key
              value = metric_dimension.value
            }
          }
        }
      }
    }
  }

  dynamic "step_adjustment" {
    for_each = each.value.step_adjustments

    content {
      scaling_adjustment          = step_adjustment.value.scaling_adjustment
      metric_interval_lower_bound = step_adjustment.value.metric_interval_lower_bound
      metric_interval_upper_bound = step_adjustment.value.metric_interval_upper_bound
    }
  }

  dynamic "predictive_scaling_configuration" {
    for_each = each.value.predictive != null ? [each.value.predictive] : []

    content {
      mode                         = predictive_scaling_configuration.value.mode
      scheduling_buffer_time       = predictive_scaling_configuration.value.scheduling_buffer_time
      max_capacity_breach_behavior = predictive_scaling_configuration.value.max_capacity_breach_behavior
      max_capacity_buffer          = predictive_scaling_configuration.value.max_capacity_buffer

      metric_specification {
        target_value = predictive_scaling_configuration.value.target_value

        predefined_metric_pair_specification {
          predefined_metric_type = predictive_scaling_configuration.value.predefined_metric_type
          resource_label         = predictive_scaling_configuration.value.resource_label
        }
      }
    }
  }
}

resource "aws_autoscaling_schedule" "this" {
  for_each = var.scheduled_actions

  scheduled_action_name  = "${var.name}-${each.key}"
  autoscaling_group_name = aws_autoscaling_group.this.name

  min_size         = each.value.min_size
  max_size         = each.value.max_size
  desired_capacity = each.value.desired_capacity

  start_time = each.value.start_time
  end_time   = each.value.end_time
  recurrence = each.value.recurrence
  time_zone  = each.value.time_zone
}
