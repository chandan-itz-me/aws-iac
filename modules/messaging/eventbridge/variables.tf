variable "name" {
  description = "Name prefix applied to the bus, rules, schedules and IAM role created by this module."
  type        = string
}

variable "create_bus" {
  description = "Whether to create a custom event bus. When false the module targets an existing bus."
  type        = bool
  default     = false
}

variable "bus_name" {
  description = "Name of the event bus. Defaults to var.name when creating a bus and to 'default' otherwise."
  type        = string
  default     = null
}

variable "bus_description" {
  description = "Description of the custom event bus."
  type        = string
  default     = null
}

variable "bus_event_source_name" {
  description = "Partner event source name to associate with the custom event bus."
  type        = string
  default     = null
}

variable "bus_kms_key_identifier" {
  description = "KMS key identifier used to encrypt events at rest on the custom event bus."
  type        = string
  default     = null
}

variable "bus_policy_json" {
  description = "JSON resource policy attached to the custom event bus. Only applied when create_bus is true."
  type        = string
  default     = null
}

variable "archives" {
  description = "Map of event archives created against the bus, keyed by a stable logical name."
  type = map(object({
    name           = optional(string)
    description    = optional(string)
    event_pattern  = optional(string)
    retention_days = optional(number, 0)
  }))
  default = {}
}

variable "rules" {
  description = "Map of EventBridge rules. Each rule must set exactly one of event_pattern or schedule_expression."
  type = map(object({
    name                = optional(string)
    description         = optional(string)
    event_pattern       = optional(string)
    schedule_expression = optional(string)
    state               = optional(string, "ENABLED")
    role_arn            = optional(string)
    force_destroy       = optional(bool, false)
  }))
  default = {}

  validation {
    condition = alltrue([
      for r in var.rules : (r.event_pattern == null) != (r.schedule_expression == null)
    ])
    error_message = "Each rule must set exactly one of event_pattern or schedule_expression."
  }

  validation {
    condition = alltrue([
      for r in var.rules : contains(
        ["ENABLED", "DISABLED", "ENABLED_WITH_ALL_CLOUDTRAIL_MANAGEMENT_EVENTS"],
        r.state
      )
    ])
    error_message = "Rule state must be ENABLED, DISABLED or ENABLED_WITH_ALL_CLOUDTRAIL_MANAGEMENT_EVENTS."
  }
}

variable "targets" {
  description = "Map of rule targets, keyed by a stable logical name. rule_key must reference a key in var.rules."
  type = map(object({
    rule_key   = string
    target_id  = optional(string)
    arn        = string
    role_arn   = optional(string)
    input      = optional(string)
    input_path = optional(string)

    input_transformer = optional(object({
      input_paths    = optional(map(string))
      input_template = string
    }))

    retry_policy = optional(object({
      maximum_event_age_in_seconds = optional(number)
      maximum_retry_attempts       = optional(number)
    }))

    dead_letter_arn = optional(string)

    run_command_targets = optional(list(object({
      key    = string
      values = list(string)
    })), [])

    ecs_target = optional(object({
      task_definition_arn     = string
      task_count              = optional(number)
      launch_type             = optional(string)
      platform_version        = optional(string)
      group                   = optional(string)
      enable_ecs_managed_tags = optional(bool)
      enable_execute_command  = optional(bool)
      propagate_tags          = optional(string)
      tags                    = optional(map(string))
      network_configuration = optional(object({
        subnets          = list(string)
        security_groups  = optional(list(string))
        assign_public_ip = optional(bool)
      }))
    }))

    batch_target = optional(object({
      job_definition = string
      job_name       = string
      array_size     = optional(number)
      job_attempts   = optional(number)
    }))

    http_target = optional(object({
      path_parameter_values   = optional(list(string))
      query_string_parameters = optional(map(string))
      header_parameters       = optional(map(string))
    }))

    sqs_message_group_id = optional(string)
  }))
  default = {}

  validation {
    condition = alltrue([
      for t in var.targets : length(compact([t.input, t.input_path])) < 2
    ])
    error_message = "A target cannot set both input and input_path."
  }
}

variable "create_target_role" {
  description = "Whether to create an IAM role that EventBridge assumes when invoking targets."
  type        = bool
  default     = false
}

variable "target_role_actions" {
  description = "Actions granted by the module-created target role."
  type        = list(string)
  default = [
    "ecs:RunTask",
    "events:PutEvents",
    "kinesis:PutRecord",
    "lambda:InvokeFunction",
    "sns:Publish",
    "sqs:SendMessage",
    "states:StartExecution",
  ]
}

variable "target_role_resource_arns" {
  description = "Resource ARNs the target role may act on. Defaults to the ARNs declared in var.targets."
  type        = list(string)
  default     = []
}

variable "lambda_permissions" {
  description = "Map of Lambda invoke permissions so EventBridge can call Lambda targets."
  type = map(object({
    function_name = string
    rule_key      = optional(string)
    source_arn    = optional(string)
    statement_id  = optional(string)
    qualifier     = optional(string)
    principal     = optional(string, "events.amazonaws.com")
  }))
  default = {}

  validation {
    condition = alltrue([
      for p in var.lambda_permissions : p.rule_key != null || p.source_arn != null
    ])
    error_message = "Each lambda permission must set either rule_key or source_arn."
  }
}

variable "schedules" {
  description = "Map of EventBridge Scheduler schedules, keyed by a stable logical name."
  type = map(object({
    name                         = optional(string)
    group_name                   = optional(string)
    description                  = optional(string)
    state                        = optional(string, "ENABLED")
    schedule_expression          = string
    schedule_expression_timezone = optional(string)
    start_date                   = optional(string)
    end_date                     = optional(string)
    kms_key_arn                  = optional(string)

    flexible_time_window = optional(object({
      mode                      = optional(string, "OFF")
      maximum_window_in_minutes = optional(number)
      }), {
      mode = "OFF"
    })

    target = object({
      arn             = string
      role_arn        = string
      input           = optional(string)
      dead_letter_arn = optional(string)
      retry_policy = optional(object({
        maximum_event_age_in_seconds = optional(number)
        maximum_retry_attempts       = optional(number)
      }))
    })
  }))
  default = {}

  validation {
    condition = alltrue([
      for s in var.schedules : contains(["ENABLED", "DISABLED"], s.state)
    ])
    error_message = "Schedule state must be ENABLED or DISABLED."
  }

  validation {
    condition = alltrue([
      for s in var.schedules : contains(["OFF", "FLEXIBLE"], s.flexible_time_window.mode)
    ])
    error_message = "flexible_time_window.mode must be 'OFF' or 'FLEXIBLE'."
  }
}

variable "tags" {
  description = "Tags applied to every resource created by this module."
  type        = map(string)
  default     = {}
}
