variable "name" {
  description = "Name prefix applied to log groups, filters and query definitions created by this module."
  type        = string
}

variable "retention_in_days" {
  description = "Default retention applied to log groups that do not override it."
  type        = number
  default     = 30

  validation {
    condition = contains(
      [0, 1, 3, 5, 7, 14, 30, 60, 90, 120, 150, 180, 365, 400, 545, 731, 1096, 1827, 2192, 2557, 2922, 3288, 3653],
      var.retention_in_days
    )
    error_message = "retention_in_days must be one of the retention periods supported by CloudWatch Logs, or 0 for never expire."
  }
}

variable "kms_key_id" {
  description = "Default KMS key ARN used to encrypt log groups that do not override it."
  type        = string
  default     = null
}

variable "log_groups" {
  description = "Map of log groups to create, keyed by a stable logical name."
  type = map(object({
    name              = optional(string)
    retention_in_days = optional(number)
    kms_key_id        = optional(string)
    log_group_class   = optional(string, "STANDARD")
    skip_destroy      = optional(bool, false)
    tags              = optional(map(string), {})
  }))
  default = {}

  validation {
    condition = alltrue([
      for g in var.log_groups : contains(["STANDARD", "INFREQUENT_ACCESS"], g.log_group_class)
    ])
    error_message = "log_group_class must be 'STANDARD' or 'INFREQUENT_ACCESS'."
  }

  validation {
    condition = alltrue([
      for g in var.log_groups : g.retention_in_days == null || contains(
        [0, 1, 3, 5, 7, 14, 30, 60, 90, 120, 150, 180, 365, 400, 545, 731, 1096, 1827, 2192, 2557, 2922, 3288, 3653],
        coalesce(g.retention_in_days, 30)
      )
    ])
    error_message = "Each log group retention_in_days must be a retention period supported by CloudWatch Logs."
  }
}

variable "log_streams" {
  description = "Map of log streams to create, keyed by a stable logical name. log_group_key must reference a key in var.log_groups."
  type = map(object({
    log_group_key = string
    name          = optional(string)
  }))
  default = {}
}

variable "metric_filters" {
  description = "Map of metric filters, keyed by a stable logical name. log_group_key must reference a key in var.log_groups."
  type = map(object({
    log_group_key = string
    name          = optional(string)
    pattern       = string
    metric_transformation = object({
      name          = string
      namespace     = string
      value         = string
      default_value = optional(string)
      unit          = optional(string)
      dimensions    = optional(map(string))
    })
  }))
  default = {}
}

variable "subscription_filters" {
  description = "Map of subscription filters delivering log events to Lambda, Kinesis or Firehose."
  type = map(object({
    log_group_key   = string
    name            = optional(string)
    filter_pattern  = string
    destination_arn = string
    role_arn        = optional(string)
    distribution    = optional(string)
  }))
  default = {}

  validation {
    condition = alltrue([
      for f in var.subscription_filters :
      f.distribution == null || contains(["Random", "ByLogStream"], coalesce(f.distribution, "ByLogStream"))
    ])
    error_message = "distribution must be 'Random' or 'ByLogStream'."
  }
}

variable "create_resource_policy" {
  description = "Whether to create a CloudWatch Logs resource policy allowing AWS services to deliver logs."
  type        = bool
  default     = false
}

variable "resource_policy_json" {
  description = "JSON resource policy document. When null the module generates one from the service principal settings."
  type        = string
  default     = null
}

variable "resource_policy_service_principals" {
  description = "Service principals allowed to deliver logs, for example route53.amazonaws.com or es.amazonaws.com."
  type        = list(string)
  default     = []
}

variable "resource_policy_resource_arns" {
  description = "Log group ARN patterns covered by the generated resource policy. Defaults to the log groups created here."
  type        = list(string)
  default     = []
}

variable "query_definitions" {
  description = "Map of saved CloudWatch Logs Insights queries, keyed by a stable logical name."
  type = map(object({
    name            = optional(string)
    query_string    = string
    log_group_keys  = optional(list(string), [])
    log_group_names = optional(list(string), [])
  }))
  default = {}
}

variable "tags" {
  description = "Tags applied to every resource created by this module."
  type        = map(string)
  default     = {}
}
