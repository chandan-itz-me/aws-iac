variable "name" {
  description = "Name prefix applied to the table and all associated resources."
  type        = string
}

variable "table_name" {
  description = "Explicit table name. Defaults to var.name."
  type        = string
  default     = null
}

variable "billing_mode" {
  description = "Capacity mode of the table. Valid values: PAY_PER_REQUEST, PROVISIONED."
  type        = string
  default     = "PAY_PER_REQUEST"

  validation {
    condition     = contains(["PAY_PER_REQUEST", "PROVISIONED"], var.billing_mode)
    error_message = "billing_mode must be either 'PAY_PER_REQUEST' or 'PROVISIONED'."
  }
}

variable "hash_key" {
  description = "Attribute used as the table partition key."
  type        = string
}

variable "range_key" {
  description = "Attribute used as the table sort key."
  type        = string
  default     = null
}

variable "attributes" {
  description = "Attribute definitions for every key used by the table and its indexes."
  type = list(object({
    name = string
    type = string
  }))

  validation {
    condition     = alltrue([for a in var.attributes : contains(["S", "N", "B"], a.type)])
    error_message = "Each attribute type must be one of S, N or B."
  }
}

variable "read_capacity" {
  description = "Provisioned read capacity units. Only used when billing_mode is PROVISIONED."
  type        = number
  default     = null
}

variable "write_capacity" {
  description = "Provisioned write capacity units. Only used when billing_mode is PROVISIONED."
  type        = number
  default     = null
}

variable "global_secondary_indexes" {
  description = "Map of global secondary indexes keyed by index name."
  type = map(object({
    hash_key           = string
    range_key          = optional(string)
    projection_type    = optional(string, "ALL")
    non_key_attributes = optional(list(string))
    read_capacity      = optional(number)
    write_capacity     = optional(number)
  }))
  default = {}
}

variable "local_secondary_indexes" {
  description = "Map of local secondary indexes keyed by index name."
  type = map(object({
    range_key          = string
    projection_type    = optional(string, "ALL")
    non_key_attributes = optional(list(string))
  }))
  default = {}
}

variable "ttl_attribute_name" {
  description = "Attribute holding the TTL timestamp. TTL is disabled when null."
  type        = string
  default     = null
}

variable "point_in_time_recovery_enabled" {
  description = "Whether point-in-time recovery is enabled for the table."
  type        = bool
  default     = true
}

variable "server_side_encryption_enabled" {
  description = "Whether to encrypt the table with a customer managed or AWS managed KMS key instead of the DynamoDB owned key."
  type        = bool
  default     = true
}

variable "kms_key_arn" {
  description = "ARN of the KMS key used to encrypt the table. Defaults to the AWS managed DynamoDB key."
  type        = string
  default     = null
}

variable "stream_enabled" {
  description = "Whether DynamoDB Streams is enabled on the table."
  type        = bool
  default     = false
}

variable "stream_view_type" {
  description = "Stream record content. Valid values: KEYS_ONLY, NEW_IMAGE, OLD_IMAGE, NEW_AND_OLD_IMAGES."
  type        = string
  default     = "NEW_AND_OLD_IMAGES"

  validation {
    condition     = contains(["KEYS_ONLY", "NEW_IMAGE", "OLD_IMAGE", "NEW_AND_OLD_IMAGES"], var.stream_view_type)
    error_message = "stream_view_type must be one of KEYS_ONLY, NEW_IMAGE, OLD_IMAGE or NEW_AND_OLD_IMAGES."
  }
}

variable "table_class" {
  description = "Storage class of the table. Valid values: STANDARD, STANDARD_INFREQUENT_ACCESS."
  type        = string
  default     = "STANDARD"

  validation {
    condition     = contains(["STANDARD", "STANDARD_INFREQUENT_ACCESS"], var.table_class)
    error_message = "table_class must be either 'STANDARD' or 'STANDARD_INFREQUENT_ACCESS'."
  }
}

variable "deletion_protection_enabled" {
  description = "Whether deletion protection is enabled for the table."
  type        = bool
  default     = true
}

variable "replicas" {
  description = "Global table replicas keyed by an arbitrary label."
  type = map(object({
    region_name            = string
    kms_key_arn            = optional(string)
    propagate_tags         = optional(bool, true)
    point_in_time_recovery = optional(bool, true)
  }))
  default = {}
}

variable "autoscaling_enabled" {
  description = "Whether to manage Application Auto Scaling for provisioned capacity. Ignored unless billing_mode is PROVISIONED."
  type        = bool
  default     = false
}

variable "autoscaling_read" {
  description = "Table read capacity autoscaling configuration."
  type = object({
    min_capacity       = number
    max_capacity       = number
    target_value       = optional(number, 70)
    scale_in_cooldown  = optional(number, 60)
    scale_out_cooldown = optional(number, 60)
  })
  default = null
}

variable "autoscaling_write" {
  description = "Table write capacity autoscaling configuration."
  type = object({
    min_capacity       = number
    max_capacity       = number
    target_value       = optional(number, 70)
    scale_in_cooldown  = optional(number, 60)
    scale_out_cooldown = optional(number, 60)
  })
  default = null
}

variable "autoscaling_indexes" {
  description = "Per global secondary index autoscaling configuration keyed by index name."
  type = map(object({
    read = optional(object({
      min_capacity       = number
      max_capacity       = number
      target_value       = optional(number, 70)
      scale_in_cooldown  = optional(number, 60)
      scale_out_cooldown = optional(number, 60)
    }))
    write = optional(object({
      min_capacity       = number
      max_capacity       = number
      target_value       = optional(number, 70)
      scale_in_cooldown  = optional(number, 60)
      scale_out_cooldown = optional(number, 60)
    }))
  }))
  default = {}
}

variable "tags" {
  description = "Tags applied to every resource created by this module."
  type        = map(string)
  default     = {}
}
