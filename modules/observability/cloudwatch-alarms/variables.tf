variable "name" {
  description = "Name prefix applied to every alarm and dashboard created by this module."
  type        = string
}

variable "default_alarm_actions" {
  description = "Action ARNs used by alarms that do not declare their own alarm_actions."
  type        = list(string)
  default     = []
}

variable "default_ok_actions" {
  description = "Action ARNs used by alarms that do not declare their own ok_actions."
  type        = list(string)
  default     = []
}

variable "default_insufficient_data_actions" {
  description = "Action ARNs used by alarms that do not declare their own insufficient_data_actions."
  type        = list(string)
  default     = []
}

variable "metric_alarms" {
  description = "Map of metric alarms, keyed by a suffix appended to var.name. Set either a plain metric or metric_query, never both."
  type = map(object({
    alarm_description   = optional(string)
    actions_enabled     = optional(bool, true)
    comparison_operator = string
    evaluation_periods  = number
    datapoints_to_alarm = optional(number)
    threshold           = optional(number)
    threshold_metric_id = optional(string)
    treat_missing_data  = optional(string, "missing")

    metric_name        = optional(string)
    namespace          = optional(string)
    period             = optional(number)
    statistic          = optional(string)
    extended_statistic = optional(string)
    unit               = optional(string)
    dimensions         = optional(map(string))

    alarm_actions             = optional(list(string))
    ok_actions                = optional(list(string))
    insufficient_data_actions = optional(list(string))

    metric_query = optional(list(object({
      id          = string
      account_id  = optional(string)
      expression  = optional(string)
      label       = optional(string)
      period      = optional(number)
      return_data = optional(bool)
      metric = optional(object({
        metric_name = string
        namespace   = string
        period      = number
        stat        = string
        unit        = optional(string)
        dimensions  = optional(map(string))
      }))
    })), [])
  }))
  default = {}

  validation {
    condition = alltrue([
      for a in var.metric_alarms : (a.metric_name == null) != (length(a.metric_query) == 0)
    ])
    error_message = "Each alarm must define either a plain metric (metric_name) or a metric_query list, but not both."
  }

  validation {
    condition = alltrue([
      for a in var.metric_alarms :
      a.metric_name == null || ((a.statistic == null) != (a.extended_statistic == null))
    ])
    error_message = "Plain metric alarms must set exactly one of statistic or extended_statistic."
  }

  validation {
    condition = alltrue([
      for a in var.metric_alarms : contains(
        ["breaching", "notBreaching", "ignore", "missing"],
        a.treat_missing_data
      )
    ])
    error_message = "treat_missing_data must be one of breaching, notBreaching, ignore or missing."
  }

  validation {
    condition = alltrue([
      for a in var.metric_alarms : contains(
        [
          "GreaterThanOrEqualToThreshold",
          "GreaterThanThreshold",
          "LessThanThreshold",
          "LessThanOrEqualToThreshold",
          "LessThanLowerOrGreaterThanUpperThreshold",
          "LessThanLowerThreshold",
          "GreaterThanUpperThreshold",
        ],
        a.comparison_operator
      )
    ])
    error_message = "comparison_operator must be a valid CloudWatch comparison operator."
  }
}

variable "composite_alarms" {
  description = "Map of composite alarms, keyed by a suffix appended to var.name."
  type = map(object({
    alarm_description = optional(string)
    actions_enabled   = optional(bool, true)
    alarm_rule        = string

    alarm_actions             = optional(list(string))
    ok_actions                = optional(list(string))
    insufficient_data_actions = optional(list(string))

    actions_suppressor = optional(object({
      alarm            = string
      extension_period = number
      wait_period      = number
    }))
  }))
  default = {}
}

variable "dashboards" {
  description = "Map of CloudWatch dashboards, keyed by a suffix appended to var.name."
  type = map(object({
    dashboard_name = optional(string)
    dashboard_body = string
  }))
  default = {}
}

variable "tags" {
  description = "Tags applied to every resource created by this module."
  type        = map(string)
  default     = {}
}
