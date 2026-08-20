variable "name" {
  description = "Name of the ECS cluster and prefix for its associated resources."
  type        = string
}

variable "container_insights" {
  description = "Container Insights setting for the cluster. Valid values: enabled, enhanced, disabled."
  type        = string
  default     = "enabled"

  validation {
    condition     = contains(["enabled", "enhanced", "disabled"], var.container_insights)
    error_message = "container_insights must be one of enabled, enhanced or disabled."
  }
}

variable "fargate_capacity_providers" {
  description = "Fargate capacity providers registered with the cluster."
  type        = list(string)
  default     = ["FARGATE", "FARGATE_SPOT"]
}

variable "ec2_capacity_providers" {
  description = "EC2 capacity providers keyed by suffix, each backed by an existing auto scaling group ARN."
  type = map(object({
    auto_scaling_group_arn         = string
    managed_termination_protection = optional(string, "ENABLED")
    managed_draining               = optional(string, "ENABLED")
    managed_scaling_status         = optional(string, "ENABLED")
    target_capacity                = optional(number, 100)
    minimum_scaling_step_size      = optional(number, 1)
    maximum_scaling_step_size      = optional(number, 100)
    instance_warmup_period         = optional(number, 300)
  }))
  default = {}
}

variable "default_capacity_provider_strategy" {
  description = "Default capacity provider strategy applied to services that do not declare their own."
  type = list(object({
    capacity_provider = string
    weight            = optional(number, 1)
    base              = optional(number)
  }))
  default = []
}

variable "enable_execute_command_configuration" {
  description = "Whether to manage the cluster execute-command configuration."
  type        = bool
  default     = true
}

variable "execute_command_kms_key_id" {
  description = "KMS key ID used to encrypt the execute-command session channel."
  type        = string
  default     = null
}

variable "execute_command_logging" {
  description = "Execute-command log destination. Valid values: NONE, DEFAULT, OVERRIDE."
  type        = string
  default     = "OVERRIDE"

  validation {
    condition     = contains(["NONE", "DEFAULT", "OVERRIDE"], var.execute_command_logging)
    error_message = "execute_command_logging must be one of NONE, DEFAULT or OVERRIDE."
  }
}

variable "execute_command_cloudwatch_encryption_enabled" {
  description = "Whether execute-command logs sent to CloudWatch are encrypted."
  type        = bool
  default     = true
}

variable "execute_command_log_group_name" {
  description = "Existing CloudWatch log group for execute-command logs. Ignored when create_log_group is true."
  type        = string
  default     = null
}

variable "execute_command_s3_bucket_name" {
  description = "S3 bucket receiving execute-command logs."
  type        = string
  default     = null
}

variable "execute_command_s3_key_prefix" {
  description = "Key prefix for execute-command logs written to S3."
  type        = string
  default     = null
}

variable "execute_command_s3_encryption_enabled" {
  description = "Whether execute-command logs written to S3 are encrypted."
  type        = bool
  default     = true
}

variable "service_connect_namespace_arn" {
  description = "ARN of a Cloud Map namespace used as the default Service Connect namespace."
  type        = string
  default     = null
}

variable "create_log_group" {
  description = "Whether the module creates a CloudWatch log group for the cluster."
  type        = bool
  default     = true
}

variable "log_retention_in_days" {
  description = "Retention applied to the module-created log group."
  type        = number
  default     = 30
}

variable "log_kms_key_arn" {
  description = "KMS key ARN used to encrypt the module-created log group."
  type        = string
  default     = null
}

variable "tags" {
  description = "Tags applied to every resource created by this module."
  type        = map(string)
  default     = {}
}
