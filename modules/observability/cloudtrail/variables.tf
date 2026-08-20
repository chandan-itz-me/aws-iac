variable "name" {
  description = "Name of the CloudTrail trail and prefix applied to all associated resources."
  type        = string
}

variable "enable_logging" {
  description = "Whether the trail is actively delivering events to its destinations."
  type        = bool
  default     = true
}

variable "is_multi_region_trail" {
  description = "Whether the trail captures events from every region."
  type        = bool
  default     = true
}

variable "is_organization_trail" {
  description = "Whether the trail is an organization trail created from the management account."
  type        = bool
  default     = false
}

variable "include_global_service_events" {
  description = "Whether the trail records events from global services such as IAM."
  type        = bool
  default     = true
}

variable "enable_log_file_validation" {
  description = "Whether CloudTrail produces signed digest files for log integrity validation."
  type        = bool
  default     = true
}

variable "organization_id" {
  description = "AWS Organizations identifier used to grant the organization log prefix in the bucket policy."
  type        = string
  default     = null
}

variable "kms_key_id" {
  description = "ARN or ID of the KMS key used to encrypt trail log files and, when SSE-KMS is selected, the log bucket."
  type        = string
  default     = null
}

variable "sns_topic_name" {
  description = "Name or ARN of an existing SNS topic notified when new log files are delivered."
  type        = string
  default     = null
}

variable "create_s3_bucket" {
  description = "Whether to create the S3 bucket that stores trail log files."
  type        = bool
  default     = true
}

variable "s3_bucket_name" {
  description = "Name of the log bucket. Required when create_s3_bucket is false; otherwise defaults to a name derived from name and the current account id."
  type        = string
  default     = null
}

variable "s3_key_prefix" {
  description = "Key prefix under which trail log files are written in the bucket."
  type        = string
  default     = null
}

variable "s3_force_destroy" {
  description = "Whether the created log bucket can be destroyed while it still contains objects."
  type        = bool
  default     = false
}

variable "s3_sse_algorithm" {
  description = "Server-side encryption algorithm for the created log bucket. Valid values: AES256, aws:kms."
  type        = string
  default     = "AES256"

  validation {
    condition     = contains(["AES256", "aws:kms"], var.s3_sse_algorithm)
    error_message = "s3_sse_algorithm must be 'AES256' or 'aws:kms'."
  }
}

variable "s3_log_expiration_days" {
  description = "Number of days after which current log objects expire. Set to null to disable the lifecycle configuration."
  type        = number
  default     = 365
}

variable "s3_noncurrent_version_expiration_days" {
  description = "Number of days after which noncurrent log object versions are deleted."
  type        = number
  default     = 90
}

variable "create_cloudwatch_log_group" {
  description = "Whether to create a CloudWatch log group and delivery role for the trail."
  type        = bool
  default     = false
}

variable "cloudwatch_log_group_retention_in_days" {
  description = "Retention period of the created CloudWatch log group in days."
  type        = number
  default     = 90
}

variable "cloudwatch_log_group_kms_key_id" {
  description = "ARN of the KMS key used to encrypt the created CloudWatch log group."
  type        = string
  default     = null
}

variable "cloud_watch_logs_group_arn" {
  description = "ARN of an existing CloudWatch log group to deliver events to when create_cloudwatch_log_group is false."
  type        = string
  default     = null
}

variable "cloud_watch_logs_role_arn" {
  description = "ARN of an existing IAM role CloudTrail assumes to write to CloudWatch Logs when create_cloudwatch_log_group is false."
  type        = string
  default     = null
}

variable "event_selectors" {
  description = "Basic event selectors keyed by an arbitrary identifier. Cannot be combined with advanced_event_selectors."
  type = map(object({
    read_write_type                  = optional(string, "All")
    include_management_events        = optional(bool, true)
    exclude_management_event_sources = optional(list(string))
    data_resource = optional(list(object({
      type   = string
      values = list(string)
    })), [])
  }))
  default = {}

  validation {
    condition     = alltrue([for s in var.event_selectors : contains(["ReadOnly", "WriteOnly", "All"], s.read_write_type)])
    error_message = "event_selectors read_write_type must be one of ReadOnly, WriteOnly or All."
  }
}

variable "advanced_event_selectors" {
  description = "Advanced event selectors keyed by selector name. Cannot be combined with event_selectors."
  type = map(object({
    field_selector = list(object({
      field           = string
      equals          = optional(list(string))
      not_equals      = optional(list(string))
      starts_with     = optional(list(string))
      not_starts_with = optional(list(string))
      ends_with       = optional(list(string))
      not_ends_with   = optional(list(string))
    }))
  }))
  default = {}
}

variable "insight_selectors" {
  description = "CloudTrail Insights types to enable. Valid values: ApiCallRateInsight, ApiErrorRateInsight."
  type        = list(string)
  default     = []

  validation {
    condition     = alltrue([for s in var.insight_selectors : contains(["ApiCallRateInsight", "ApiErrorRateInsight"], s)])
    error_message = "insight_selectors entries must be 'ApiCallRateInsight' or 'ApiErrorRateInsight'."
  }
}

variable "tags" {
  description = "Tags applied to every resource created by this module."
  type        = map(string)
  default     = {}
}
