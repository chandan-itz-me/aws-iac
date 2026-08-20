variable "name" {
  description = "Name prefix for the queue. A '.fifo' suffix is appended automatically for FIFO queues."
  type        = string
}

variable "use_name_prefix" {
  description = "Whether to treat name as a prefix and let AWS generate a unique suffix. Ignored for FIFO queues."
  type        = bool
  default     = false
}

variable "fifo_queue" {
  description = "Whether to create a FIFO queue."
  type        = bool
  default     = false
}

variable "content_based_deduplication" {
  description = "Whether to enable content based deduplication. Only honoured for FIFO queues."
  type        = bool
  default     = false
}

variable "deduplication_scope" {
  description = "Scope of FIFO deduplication. Valid values: messageGroup, queue."
  type        = string
  default     = null

  validation {
    condition     = var.deduplication_scope == null || contains(["messageGroup", "queue"], coalesce(var.deduplication_scope, "queue"))
    error_message = "deduplication_scope must be 'messageGroup' or 'queue'."
  }
}

variable "fifo_throughput_limit" {
  description = "FIFO throughput limit. Valid values: perQueue, perMessageGroupId."
  type        = string
  default     = null

  validation {
    condition     = var.fifo_throughput_limit == null || contains(["perQueue", "perMessageGroupId"], coalesce(var.fifo_throughput_limit, "perQueue"))
    error_message = "fifo_throughput_limit must be 'perQueue' or 'perMessageGroupId'."
  }
}

variable "visibility_timeout_seconds" {
  description = "Time a message stays invisible after being received, in seconds."
  type        = number
  default     = 30
}

variable "message_retention_seconds" {
  description = "How long messages are retained in the queue, in seconds."
  type        = number
  default     = 345600
}

variable "max_message_size" {
  description = "Maximum message size accepted by the queue, in bytes."
  type        = number
  default     = 262144
}

variable "delay_seconds" {
  description = "Delay applied to every message added to the queue, in seconds."
  type        = number
  default     = 0
}

variable "receive_wait_time_seconds" {
  description = "Long polling wait time for ReceiveMessage calls, in seconds."
  type        = number
  default     = 20
}

variable "sqs_managed_sse_enabled" {
  description = "Whether to use SQS owned encryption keys. Ignored when kms_master_key_id is set."
  type        = bool
  default     = true
}

variable "kms_master_key_id" {
  description = "KMS key id, alias or ARN used for encryption at rest instead of SQS managed keys."
  type        = string
  default     = null
}

variable "kms_data_key_reuse_period_seconds" {
  description = "How long SQS can reuse a KMS data key before calling KMS again, in seconds."
  type        = number
  default     = 300
}

variable "create_dead_letter_queue" {
  description = "Whether to create a dead letter queue and wire it to the main queue via a redrive policy."
  type        = bool
  default     = true
}

variable "dead_letter_max_receive_count" {
  description = "Number of receives after which a message is moved to the dead letter queue."
  type        = number
  default     = 5
}

variable "dead_letter_message_retention_seconds" {
  description = "How long messages are retained in the dead letter queue, in seconds."
  type        = number
  default     = 1209600
}

variable "redrive_policy" {
  description = "JSON redrive policy pointing at an existing dead letter queue. Ignored when create_dead_letter_queue is true."
  type        = string
  default     = null
}

variable "create_queue_policy" {
  description = "Whether to attach a resource policy to the queue."
  type        = bool
  default     = true
}

variable "policy_json" {
  description = "Additional JSON policy document merged into the generated queue policy."
  type        = string
  default     = null
}

variable "allowed_sns_topic_arns" {
  description = "SNS topic ARNs allowed to deliver messages to the queue."
  type        = list(string)
  default     = []
}

variable "allowed_eventbridge_rule_arns" {
  description = "EventBridge rule ARNs allowed to deliver messages to the queue."
  type        = list(string)
  default     = []
}

variable "allowed_s3_source_arns" {
  description = "S3 bucket ARNs allowed to deliver event notifications to the queue."
  type        = list(string)
  default     = []
}

variable "tags" {
  description = "Tags applied to every resource created by this module."
  type        = map(string)
  default     = {}
}
