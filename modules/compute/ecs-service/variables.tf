variable "name" {
  description = "Name of the ECS service and prefix applied to all associated resources."
  type        = string
}

variable "cluster_arn" {
  description = "ARN of the ECS cluster the service runs in."
  type        = string
}

variable "cluster_name" {
  description = "Name of the ECS cluster, used to build the Application Auto Scaling resource id."
  type        = string
}

variable "family" {
  description = "Task definition family. Defaults to the module name when null."
  type        = string
  default     = null
}

variable "cpu" {
  description = "CPU units reserved by the task, as a string (for example \"256\")."
  type        = string
  default     = "256"
}

variable "memory" {
  description = "Memory in MiB reserved by the task, as a string (for example \"512\")."
  type        = string
  default     = "512"
}

variable "network_mode" {
  description = "Docker networking mode for the task. Valid values: awsvpc, bridge, host, none."
  type        = string
  default     = "awsvpc"

  validation {
    condition     = contains(["awsvpc", "bridge", "host", "none"], var.network_mode)
    error_message = "network_mode must be one of awsvpc, bridge, host or none."
  }
}

variable "requires_compatibilities" {
  description = "Launch types the task definition must be compatible with. Valid values: EC2, FARGATE, EXTERNAL."
  type        = list(string)
  default     = ["FARGATE"]

  validation {
    condition     = alltrue([for c in var.requires_compatibilities : contains(["EC2", "FARGATE", "EXTERNAL"], c)])
    error_message = "requires_compatibilities entries must be one of EC2, FARGATE or EXTERNAL."
  }
}

variable "runtime_platform" {
  description = "Runtime platform of the task. Set cpu_architecture and operating_system_family for Fargate tasks."
  type = object({
    cpu_architecture        = optional(string, "X86_64")
    operating_system_family = optional(string, "LINUX")
  })
  default = null
}

variable "container_definitions" {
  description = "Map of container definitions keyed by container name. The key is used as the container name when name is null."
  type = map(object({
    image                    = string
    name                     = optional(string)
    essential                = optional(bool, true)
    cpu                      = optional(number)
    memory                   = optional(number)
    memory_reservation       = optional(number)
    command                  = optional(list(string))
    entrypoint               = optional(list(string))
    working_directory        = optional(string)
    user                     = optional(string)
    readonly_root_filesystem = optional(bool, true)
    environment              = optional(map(string), {})
    secrets                  = optional(map(string), {})
    mount_points = optional(list(object({
      sourceVolume  = string
      containerPath = string
      readOnly      = optional(bool, false)
    })), [])
    port_mappings = optional(list(object({
      containerPort = number
      protocol      = optional(string, "tcp")
      hostPort      = optional(number)
      name          = optional(string)
      appProtocol   = optional(string)
    })), [])
    log_configuration = optional(object({
      logDriver     = string
      options       = optional(map(string), {})
      secretOptions = optional(map(string), {})
    }))
    health_check = optional(object({
      command     = list(string)
      interval    = optional(number, 30)
      timeout     = optional(number, 5)
      retries     = optional(number, 3)
      startPeriod = optional(number)
    }))
  }))
}

variable "volumes" {
  description = "Map of task definition volumes keyed by volume name, optionally backed by EFS."
  type = map(object({
    host_path           = optional(string)
    configure_at_launch = optional(bool)
    efs = optional(object({
      file_system_id          = string
      root_directory          = optional(string, "/")
      transit_encryption      = optional(string, "ENABLED")
      transit_encryption_port = optional(number)
      access_point_id         = optional(string)
      iam                     = optional(string, "ENABLED")
    }))
  }))
  default = {}
}

variable "desired_count" {
  description = "Number of task instances to run. Ignored when scheduling_strategy is DAEMON."
  type        = number
  default     = 1
}

variable "launch_type" {
  description = "Launch type of the service. Ignored when a capacity provider strategy is supplied. Valid values: EC2, FARGATE, EXTERNAL."
  type        = string
  default     = "FARGATE"

  validation {
    condition     = contains(["EC2", "FARGATE", "EXTERNAL"], var.launch_type)
    error_message = "launch_type must be one of EC2, FARGATE or EXTERNAL."
  }
}

variable "platform_version" {
  description = "Fargate platform version used by the service."
  type        = string
  default     = null
}

variable "capacity_provider_strategy" {
  description = "Capacity provider strategy for the service. When non-empty, launch_type is not set."
  type = list(object({
    capacity_provider = string
    weight            = optional(number, 1)
    base              = optional(number)
  }))
  default = []
}

variable "scheduling_strategy" {
  description = "Scheduling strategy of the service. Valid values: REPLICA, DAEMON."
  type        = string
  default     = "REPLICA"

  validation {
    condition     = contains(["REPLICA", "DAEMON"], var.scheduling_strategy)
    error_message = "scheduling_strategy must be either REPLICA or DAEMON."
  }
}

variable "propagate_tags" {
  description = "Source of tags propagated to tasks. Valid values: SERVICE, TASK_DEFINITION, NONE."
  type        = string
  default     = "NONE"

  validation {
    condition     = contains(["SERVICE", "TASK_DEFINITION", "NONE"], var.propagate_tags)
    error_message = "propagate_tags must be one of SERVICE, TASK_DEFINITION or NONE."
  }
}

variable "enable_execute_command" {
  description = "Whether to enable ECS Exec for tasks in the service."
  type        = bool
  default     = false
}

variable "wait_for_steady_state" {
  description = "Whether Terraform waits for the service to reach a steady state before completing."
  type        = bool
  default     = false
}

variable "force_new_deployment" {
  description = "Whether to force a new deployment of the service on every apply."
  type        = bool
  default     = false
}

variable "deployment_minimum_healthy_percent" {
  description = "Lower limit, as a percentage of desired_count, of running tasks kept healthy during a deployment."
  type        = number
  default     = 100
}

variable "deployment_maximum_percent" {
  description = "Upper limit, as a percentage of desired_count, of tasks allowed to run during a deployment."
  type        = number
  default     = 200
}

variable "deployment_circuit_breaker_enabled" {
  description = "Whether the deployment circuit breaker is enabled for the service."
  type        = bool
  default     = true
}

variable "deployment_circuit_breaker_rollback" {
  description = "Whether the service rolls back to the last stable deployment when the circuit breaker trips."
  type        = bool
  default     = true
}

variable "health_check_grace_period_seconds" {
  description = "Grace period during which load balancer health check failures are ignored. Only applied when load balancers are attached."
  type        = number
  default     = 60
}

variable "subnet_ids" {
  description = "Subnet IDs the tasks are placed in. Required when network_mode is awsvpc."
  type        = list(string)
  default     = []
}

variable "security_group_ids" {
  description = "Security group IDs attached to the task ENIs. Only used when network_mode is awsvpc."
  type        = list(string)
  default     = []
}

variable "assign_public_ip" {
  description = "Whether task ENIs receive a public IP address."
  type        = bool
  default     = false
}

variable "load_balancers" {
  description = "Target groups the service registers tasks with."
  type = list(object({
    target_group_arn = string
    container_name   = string
    container_port   = number
  }))
  default = []
}

variable "service_registry" {
  description = "Service discovery registry the service registers with."
  type = object({
    registry_arn   = string
    port           = optional(number)
    container_name = optional(string)
    container_port = optional(number)
  })
  default = null
}

variable "ordered_placement_strategy" {
  description = "Ordered placement strategy applied to tasks. Only valid for EC2 launch type."
  type = list(object({
    type  = string
    field = optional(string)
  }))
  default = []

  validation {
    condition     = alltrue([for s in var.ordered_placement_strategy : contains(["binpack", "random", "spread"], s.type)])
    error_message = "ordered_placement_strategy type must be one of binpack, random or spread."
  }
}

variable "create_log_group" {
  description = "Whether to create a CloudWatch log group named /aws/ecs/<name> for the containers."
  type        = bool
  default     = true
}

variable "log_group_name" {
  description = "Name of an existing CloudWatch log group to log to. Required when create_log_group is false and the default awslogs driver is used."
  type        = string
  default     = null
}

variable "log_retention_in_days" {
  description = "Retention period of the created log group in days."
  type        = number
  default     = 30
}

variable "log_kms_key_arn" {
  description = "ARN of a KMS key used to encrypt the created log group."
  type        = string
  default     = null
}

variable "create_execution_role" {
  description = "Whether to create a task execution role with the managed AmazonECSTaskExecutionRolePolicy attached."
  type        = bool
  default     = true
}

variable "execution_role_arn" {
  description = "ARN of an existing task execution role. Used when create_execution_role is false."
  type        = string
  default     = null
}

variable "execution_role_policy_arns" {
  description = "Additional managed policy ARNs attached to the created execution role."
  type        = list(string)
  default     = []
}

variable "create_task_role" {
  description = "Whether to create a task role for the application containers."
  type        = bool
  default     = true
}

variable "task_role_arn" {
  description = "ARN of an existing task role. Used when create_task_role is false."
  type        = string
  default     = null
}

variable "task_role_policy_arns" {
  description = "Managed policy ARNs attached to the created task role."
  type        = list(string)
  default     = []
}

variable "task_role_inline_policy_json" {
  description = "Inline IAM policy document attached to the created task role."
  type        = string
  default     = null
}

variable "enable_autoscaling" {
  description = "Whether to register the service as an Application Auto Scaling target."
  type        = bool
  default     = false
}

variable "autoscaling_min_capacity" {
  description = "Minimum task count when autoscaling is enabled."
  type        = number
  default     = 1
}

variable "autoscaling_max_capacity" {
  description = "Maximum task count when autoscaling is enabled."
  type        = number
  default     = 4
}

variable "autoscaling_policies" {
  description = "Map of Application Auto Scaling policies keyed by policy suffix. Only applied when enable_autoscaling is true."
  type = map(object({
    policy_type = optional(string, "TargetTrackingScaling")
    target_tracking = optional(object({
      target_value           = number
      predefined_metric_type = string
      resource_label         = optional(string)
      scale_in_cooldown      = optional(number, 300)
      scale_out_cooldown     = optional(number, 60)
      disable_scale_in       = optional(bool, false)
    }))
    adjustment_type         = optional(string, "ChangeInCapacity")
    cooldown                = optional(number, 300)
    metric_aggregation_type = optional(string, "Average")
    step_adjustments = optional(list(object({
      scaling_adjustment          = number
      metric_interval_lower_bound = optional(string)
      metric_interval_upper_bound = optional(string)
    })), [])
  }))
  default = {}

  validation {
    condition     = alltrue([for p in var.autoscaling_policies : contains(["TargetTrackingScaling", "StepScaling"], p.policy_type)])
    error_message = "autoscaling_policies policy_type must be either TargetTrackingScaling or StepScaling."
  }
}

variable "tags" {
  description = "Tags applied to every resource created by this module."
  type        = map(string)
  default     = {}
}
