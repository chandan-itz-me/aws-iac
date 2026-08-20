variable "name" {
  description = "Name prefix applied to the launch template, auto scaling group and policies."
  type        = string
}

variable "launch_template_description" {
  description = "Description recorded on the launch template."
  type        = string
  default     = "Managed by Terraform"
}

variable "ami" {
  description = "AMI ID launched by the launch template."
  type        = string
}

variable "instance_type" {
  description = "Instance type used when instance_requirements is not supplied."
  type        = string
  default     = "t3.micro"
}

variable "instance_requirements" {
  description = "Attribute-based instance selection. When set, instance_type is ignored on the launch template."
  type = object({
    vcpu_count = object({
      min = number
      max = optional(number)
    })
    memory_mib = object({
      min = number
      max = optional(number)
    })
    cpu_manufacturers                           = optional(list(string))
    instance_generations                        = optional(list(string))
    burstable_performance                       = optional(string)
    allowed_instance_types                      = optional(list(string))
    excluded_instance_types                     = optional(list(string))
    spot_max_price_percentage_over_lowest_price = optional(number)
  })
  default = null
}

variable "key_name" {
  description = "Name of an existing EC2 key pair associated with launched instances."
  type        = string
  default     = null
}

variable "vpc_security_group_ids" {
  description = "Security group IDs attached to launched instances."
  type        = list(string)
  default     = []
}

variable "user_data" {
  description = "Plain-text user data. The module base64 encodes it before sending to the launch template."
  type        = string
  default     = null
}

variable "iam_instance_profile_name" {
  description = "Name of an existing IAM instance profile attached to launched instances."
  type        = string
  default     = null
}

variable "iam_instance_profile_arn" {
  description = "ARN of an existing IAM instance profile attached to launched instances. Mutually exclusive with iam_instance_profile_name."
  type        = string
  default     = null
}

variable "ebs_optimized" {
  description = "Whether launched instances are EBS optimized."
  type        = bool
  default     = true
}

variable "block_device_mappings" {
  description = "Block device mappings for the launch template, keyed by a logical name. Encryption is enabled by default."
  type = map(object({
    device_name  = string
    virtual_name = optional(string)
    no_device    = optional(string)
    ebs = optional(object({
      volume_size           = optional(number, 30)
      volume_type           = optional(string, "gp3")
      iops                  = optional(number)
      throughput            = optional(number)
      encrypted             = optional(bool, true)
      kms_key_id            = optional(string)
      snapshot_id           = optional(string)
      delete_on_termination = optional(bool, true)
    }), {})
  }))
  default = {}
}

variable "metadata_options" {
  description = "Instance metadata service configuration. Defaults enforce IMDSv2 with a single hop."
  type = object({
    http_endpoint               = optional(string, "enabled")
    http_tokens                 = optional(string, "required")
    http_put_response_hop_limit = optional(number, 1)
    http_protocol_ipv6          = optional(string, "disabled")
    instance_metadata_tags      = optional(string, "disabled")
  })
  default = {}

  validation {
    condition     = contains(["required", "optional"], var.metadata_options.http_tokens)
    error_message = "metadata_options.http_tokens must be 'required' or 'optional'."
  }
}

variable "enable_detailed_monitoring" {
  description = "Whether detailed CloudWatch monitoring is enabled on launched instances."
  type        = bool
  default     = true
}

variable "placement_group" {
  description = "Name of an existing placement group for launched instances."
  type        = string
  default     = null
}

variable "tag_specification_resource_types" {
  description = "Resource types that receive the module tags at launch."
  type        = list(string)
  default     = ["instance", "volume", "network-interface"]
}

variable "launch_template_version" {
  description = "Launch template version the auto scaling group tracks."
  type        = string
  default     = "$Latest"
}

variable "min_size" {
  description = "Minimum number of instances in the auto scaling group."
  type        = number
  default     = 1
}

variable "max_size" {
  description = "Maximum number of instances in the auto scaling group."
  type        = number
  default     = 3
}

variable "desired_capacity" {
  description = "Initial desired capacity. Subsequent drift is ignored so scaling policies own the value."
  type        = number
  default     = null
}

variable "subnet_ids" {
  description = "Subnet IDs the auto scaling group launches instances into."
  type        = list(string)
}

variable "target_group_arns" {
  description = "Target group ARNs the auto scaling group registers instances with."
  type        = list(string)
  default     = []
}

variable "health_check_type" {
  description = "Health check source for the auto scaling group. Valid values: EC2, ELB."
  type        = string
  default     = "EC2"

  validation {
    condition     = contains(["EC2", "ELB"], var.health_check_type)
    error_message = "health_check_type must be 'EC2' or 'ELB'."
  }
}

variable "health_check_grace_period" {
  description = "Seconds after instance launch before health checks start."
  type        = number
  default     = 300
}

variable "capacity_rebalance" {
  description = "Whether capacity rebalancing is enabled, recommended when running Spot capacity."
  type        = bool
  default     = false
}

variable "default_cooldown" {
  description = "Seconds between scaling activities for simple scaling policies."
  type        = number
  default     = null
}

variable "default_instance_warmup" {
  description = "Seconds until a newly launched instance contributes to aggregated metrics."
  type        = number
  default     = null
}

variable "termination_policies" {
  description = "Ordered list of policies used to select which instances to terminate on scale in."
  type        = list(string)
  default     = ["Default"]
}

variable "protect_from_scale_in" {
  description = "Whether new instances are protected from scale in. Required for ECS managed termination protection."
  type        = bool
  default     = false
}

variable "max_instance_lifetime" {
  description = "Maximum number of seconds an instance can be in service before replacement."
  type        = number
  default     = null
}

variable "enabled_metrics" {
  description = "Auto scaling group metrics to collect in CloudWatch."
  type        = list(string)
  default     = []
}

variable "suspended_processes" {
  description = "Auto scaling processes to suspend on the group."
  type        = list(string)
  default     = []
}

variable "wait_for_capacity_timeout" {
  description = "How long Terraform waits for capacity to become healthy. Set to \"0\" to skip waiting."
  type        = string
  default     = "10m"
}

variable "min_elb_capacity" {
  description = "Minimum number of instances that must be healthy in attached target groups before Terraform proceeds."
  type        = number
  default     = null
}

variable "mixed_instances_policy" {
  description = "Mixed instances policy combining On-Demand and Spot capacity. When set, the plain launch template block is replaced."
  type = object({
    instances_distribution = optional(object({
      on_demand_allocation_strategy            = optional(string)
      on_demand_base_capacity                  = optional(number)
      on_demand_percentage_above_base_capacity = optional(number)
      spot_allocation_strategy                 = optional(string, "price-capacity-optimized")
      spot_instance_pools                      = optional(number)
      spot_max_price                           = optional(string)
    }))
    overrides = optional(list(object({
      instance_type     = optional(string)
      weighted_capacity = optional(string)
    })), [])
  })
  default = null
}

variable "enable_instance_refresh" {
  description = "Whether launch template changes trigger a rolling instance refresh."
  type        = bool
  default     = true
}

variable "instance_refresh" {
  description = "Instance refresh strategy and rolling update preferences."
  type = object({
    strategy               = optional(string, "Rolling")
    min_healthy_percentage = optional(number, 90)
    max_healthy_percentage = optional(number)
    instance_warmup        = optional(string)
    checkpoint_percentages = optional(list(number))
    checkpoint_delay       = optional(string)
    skip_matching          = optional(bool, false)
    triggers               = optional(list(string), ["launch_template"])
  })
  default = {}
}

variable "warm_pool" {
  description = "Warm pool configuration used to pre-initialise instances ahead of scale out."
  type = object({
    pool_state                  = optional(string, "Stopped")
    min_size                    = optional(number, 0)
    max_group_prepared_capacity = optional(number)
    reuse_on_scale_in           = optional(bool)
  })
  default = null
}

variable "scaling_policies" {
  description = "Scaling policies keyed by suffix. Supply target_tracking, step_adjustments or predictive depending on policy_type."
  type = map(object({
    policy_type               = optional(string, "TargetTrackingScaling")
    adjustment_type           = optional(string)
    cooldown                  = optional(number)
    estimated_instance_warmup = optional(number)
    metric_aggregation_type   = optional(string)

    target_tracking = optional(object({
      target_value           = number
      disable_scale_in       = optional(bool, false)
      predefined_metric_type = optional(string)
      resource_label         = optional(string)
      customized_metric = optional(object({
        metric_name       = string
        namespace         = string
        statistic         = string
        unit              = optional(string)
        metric_dimensions = optional(map(string), {})
      }))
    }))

    step_adjustments = optional(list(object({
      scaling_adjustment          = number
      metric_interval_lower_bound = optional(string)
      metric_interval_upper_bound = optional(string)
    })), [])

    predictive = optional(object({
      target_value                 = number
      mode                         = optional(string, "ForecastOnly")
      scheduling_buffer_time       = optional(number)
      max_capacity_breach_behavior = optional(string)
      max_capacity_buffer          = optional(number)
      predefined_metric_type       = optional(string, "ASGCPUUtilization")
      resource_label               = optional(string)
    }))
  }))
  default = {}

  validation {
    condition = alltrue([
      for p in var.scaling_policies :
      contains(["TargetTrackingScaling", "StepScaling", "SimpleScaling", "PredictiveScaling"], p.policy_type)
    ])
    error_message = "policy_type must be one of TargetTrackingScaling, StepScaling, SimpleScaling or PredictiveScaling."
  }
}

variable "scheduled_actions" {
  description = "Scheduled capacity changes keyed by suffix. Times are ISO-8601 and recurrence is cron syntax."
  type = map(object({
    min_size         = optional(number, -1)
    max_size         = optional(number, -1)
    desired_capacity = optional(number, -1)
    start_time       = optional(string)
    end_time         = optional(string)
    recurrence       = optional(string)
    time_zone        = optional(string)
  }))
  default = {}
}

variable "tags" {
  description = "Tags applied to every resource created by this module and propagated to launched instances."
  type        = map(string)
  default     = {}
}
