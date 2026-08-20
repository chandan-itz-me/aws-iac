variable "name" {
  description = "Name prefix for the topic. A '.fifo' suffix is appended automatically for FIFO topics."
  type        = string
}

variable "display_name" {
  description = "Display name shown as the sender for SMS and email deliveries."
  type        = string
  default     = null
}

variable "fifo_topic" {
  description = "Whether to create a FIFO topic."
  type        = bool
  default     = false
}

variable "content_based_deduplication" {
  description = "Whether to enable content based deduplication. Only honoured for FIFO topics."
  type        = bool
  default     = false
}

variable "kms_master_key_id" {
  description = "KMS key id, alias or ARN used for server side encryption of messages at rest."
  type        = string
  default     = null
}

variable "delivery_policy" {
  description = "JSON delivery policy applied to the topic."
  type        = string
  default     = null
}

variable "signature_version" {
  description = "Signature version used when SNS signs published messages. Valid values: 1, 2."
  type        = number
  default     = null

  validation {
    condition     = var.signature_version == null || contains([1, 2], coalesce(var.signature_version, 1))
    error_message = "signature_version must be either 1 or 2."
  }
}

variable "tracing_config" {
  description = "X-Ray tracing mode for the topic. Valid values: PassThrough, Active."
  type        = string
  default     = null

  validation {
    condition     = var.tracing_config == null || contains(["PassThrough", "Active"], coalesce(var.tracing_config, "PassThrough"))
    error_message = "tracing_config must be 'PassThrough' or 'Active'."
  }
}

variable "http_success_feedback_role_arn" {
  description = "IAM role ARN used to log successful HTTP deliveries to CloudWatch Logs."
  type        = string
  default     = null
}

variable "http_success_feedback_sample_rate" {
  description = "Percentage of successful HTTP deliveries to log, between 0 and 100."
  type        = number
  default     = null

  validation {
    condition     = var.http_success_feedback_sample_rate == null || (coalesce(var.http_success_feedback_sample_rate, 0) >= 0 && coalesce(var.http_success_feedback_sample_rate, 0) <= 100)
    error_message = "http_success_feedback_sample_rate must be between 0 and 100."
  }
}

variable "http_failure_feedback_role_arn" {
  description = "IAM role ARN used to log failed HTTP deliveries to CloudWatch Logs."
  type        = string
  default     = null
}

variable "subscriptions" {
  description = "Map of subscriptions to create against the topic, keyed by a stable logical name."
  type = map(object({
    protocol                        = string
    endpoint                        = string
    endpoint_auto_confirms          = optional(bool, false)
    raw_message_delivery            = optional(bool, false)
    filter_policy                   = optional(string)
    filter_policy_scope             = optional(string)
    delivery_policy                 = optional(string)
    confirmation_timeout_in_minutes = optional(number)
    subscription_role_arn           = optional(string)
    redrive_policy                  = optional(string)
    dead_letter_queue_arn           = optional(string)
  }))
  default = {}

  validation {
    condition = alltrue([
      for s in var.subscriptions : contains(
        ["application", "email", "email-json", "firehose", "http", "https", "lambda", "sms", "sqs"],
        s.protocol
      )
    ])
    error_message = "Each subscription protocol must be one of application, email, email-json, firehose, http, https, lambda, sms or sqs."
  }

  validation {
    condition = alltrue([
      for s in var.subscriptions :
      s.filter_policy_scope == null || contains(["MessageAttributes", "MessageBody"], coalesce(s.filter_policy_scope, "MessageAttributes"))
    ])
    error_message = "filter_policy_scope must be 'MessageAttributes' or 'MessageBody'."
  }
}

variable "create_topic_policy" {
  description = "Whether to attach a resource policy to the topic."
  type        = bool
  default     = true
}

variable "policy_json" {
  description = "Additional JSON policy document merged into the generated topic policy."
  type        = string
  default     = null
}

variable "enable_owner_account_statement" {
  description = "Whether the generated topic policy grants the owning account the standard SNS management actions."
  type        = bool
  default     = true
}

variable "allowed_publisher_principals" {
  description = "IAM principal ARNs allowed to publish to the topic."
  type        = list(string)
  default     = []
}

variable "allowed_publisher_services" {
  description = "AWS service principals allowed to publish to the topic, for example events.amazonaws.com."
  type        = list(string)
  default     = []
}

variable "allowed_publisher_source_arns" {
  description = "Source ARNs constraining the service publisher statement via aws:SourceArn."
  type        = list(string)
  default     = []
}

variable "tags" {
  description = "Tags applied to every resource created by this module."
  type        = map(string)
  default     = {}
}
