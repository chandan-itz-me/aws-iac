variable "name" {
  description = "Name prefix applied to the bucket and all associated resources."
  type        = string
}

variable "bucket" {
  description = "Explicit bucket name. Defaults to var.name when neither bucket nor bucket_prefix is set."
  type        = string
  default     = null
}

variable "bucket_prefix" {
  description = "Prefix used to generate a unique bucket name. Mutually exclusive with bucket."
  type        = string
  default     = null
}

variable "force_destroy" {
  description = "Whether to delete all objects from the bucket so that it can be destroyed without error."
  type        = bool
  default     = false
}

variable "block_public_acls" {
  description = "Whether Amazon S3 blocks public ACLs for this bucket."
  type        = bool
  default     = true
}

variable "block_public_policy" {
  description = "Whether Amazon S3 blocks public bucket policies for this bucket."
  type        = bool
  default     = true
}

variable "ignore_public_acls" {
  description = "Whether Amazon S3 ignores public ACLs on this bucket."
  type        = bool
  default     = true
}

variable "restrict_public_buckets" {
  description = "Whether Amazon S3 restricts public bucket policies for this bucket."
  type        = bool
  default     = true
}

variable "object_ownership" {
  description = "Object ownership rule. Valid values: BucketOwnerEnforced, BucketOwnerPreferred, ObjectWriter."
  type        = string
  default     = "BucketOwnerEnforced"

  validation {
    condition     = contains(["BucketOwnerEnforced", "BucketOwnerPreferred", "ObjectWriter"], var.object_ownership)
    error_message = "object_ownership must be one of BucketOwnerEnforced, BucketOwnerPreferred or ObjectWriter."
  }
}

variable "versioning_status" {
  description = "Versioning state of the bucket. Valid values: Enabled, Suspended, Disabled."
  type        = string
  default     = "Enabled"

  validation {
    condition     = contains(["Enabled", "Suspended", "Disabled"], var.versioning_status)
    error_message = "versioning_status must be one of Enabled, Suspended or Disabled."
  }
}

variable "versioning_mfa_delete" {
  description = "MFA delete state of the bucket. Valid values: Enabled, Disabled."
  type        = string
  default     = null

  validation {
    condition     = var.versioning_mfa_delete == null || contains(["Enabled", "Disabled"], coalesce(var.versioning_mfa_delete, "Disabled"))
    error_message = "versioning_mfa_delete must be either 'Enabled' or 'Disabled'."
  }
}

variable "kms_key_arn" {
  description = "ARN of a KMS key used for server-side encryption. When null the bucket uses SSE-S3 (AES256)."
  type        = string
  default     = null
}

variable "bucket_key_enabled" {
  description = "Whether to use an S3 bucket key to reduce KMS request costs. Only meaningful with SSE-KMS."
  type        = bool
  default     = true
}

variable "lifecycle_rules" {
  description = "Map of lifecycle rules keyed by rule id."
  type = map(object({
    enabled                                = optional(bool, true)
    prefix                                 = optional(string)
    tags                                   = optional(map(string))
    object_size_greater_than               = optional(number)
    object_size_less_than                  = optional(number)
    abort_incomplete_multipart_upload_days = optional(number)
    expiration = optional(object({
      days                         = optional(number)
      date                         = optional(string)
      expired_object_delete_marker = optional(bool)
    }))
    transitions = optional(list(object({
      days          = optional(number)
      date          = optional(string)
      storage_class = string
    })), [])
    noncurrent_version_expiration = optional(object({
      noncurrent_days           = number
      newer_noncurrent_versions = optional(number)
    }))
    noncurrent_version_transitions = optional(list(object({
      noncurrent_days           = number
      newer_noncurrent_versions = optional(number)
      storage_class             = string
    })), [])
  }))
  default = {}
}

variable "logging_target_bucket" {
  description = "Name of the bucket that receives server access logs. Logging is disabled when null."
  type        = string
  default     = null
}

variable "logging_target_prefix" {
  description = "Key prefix applied to server access log objects."
  type        = string
  default     = null
}

variable "cors_rules" {
  description = "List of CORS rules applied to the bucket."
  type = list(object({
    id              = optional(string)
    allowed_headers = optional(list(string))
    allowed_methods = list(string)
    allowed_origins = list(string)
    expose_headers  = optional(list(string))
    max_age_seconds = optional(number)
  }))
  default = []
}

variable "website" {
  description = "Static website hosting configuration. Website hosting is disabled when null."
  type = object({
    index_document = optional(string)
    error_document = optional(string)
    redirect_all_requests_to = optional(object({
      host_name = string
      protocol  = optional(string)
    }))
  })
  default = null
}

variable "replication_role_arn" {
  description = "ARN of the IAM role assumed by S3 to replicate objects. Replication is disabled when null."
  type        = string
  default     = null
}

variable "replication_rules" {
  description = "Map of replication rules keyed by rule id. Requires replication_role_arn and versioning enabled."
  type = map(object({
    status                          = optional(string, "Enabled")
    priority                        = optional(number)
    prefix                          = optional(string)
    tags                            = optional(map(string))
    delete_marker_replication       = optional(bool, false)
    replicate_kms_encrypted_objects = optional(bool, false)
    destination = object({
      bucket                           = string
      storage_class                    = optional(string)
      account_id                       = optional(string)
      replica_kms_key_id               = optional(string)
      access_control_translation_owner = optional(string)
      metrics_enabled                  = optional(bool, false)
      replication_time_enabled         = optional(bool, false)
      replication_time_minutes         = optional(number, 15)
    })
  }))
  default = {}
}

variable "eventbridge_enabled" {
  description = "Whether to send all bucket events to Amazon EventBridge."
  type        = bool
  default     = false
}

variable "lambda_notifications" {
  description = "Map of Lambda notification targets keyed by notification id."
  type = map(object({
    lambda_function_arn = string
    events              = list(string)
    filter_prefix       = optional(string)
    filter_suffix       = optional(string)
  }))
  default = {}
}

variable "sqs_notifications" {
  description = "Map of SQS notification targets keyed by notification id."
  type = map(object({
    queue_arn     = string
    events        = list(string)
    filter_prefix = optional(string)
    filter_suffix = optional(string)
  }))
  default = {}
}

variable "sns_notifications" {
  description = "Map of SNS notification targets keyed by notification id."
  type = map(object({
    topic_arn     = string
    events        = list(string)
    filter_prefix = optional(string)
    filter_suffix = optional(string)
  }))
  default = {}
}

variable "object_lock_enabled" {
  description = "Whether object lock is enabled on the bucket. Cannot be changed after creation."
  type        = bool
  default     = false
}

variable "object_lock_configuration" {
  description = "Default object lock retention. Requires object_lock_enabled."
  type = object({
    mode  = string
    days  = optional(number)
    years = optional(number)
  })
  default = null

  validation {
    condition     = var.object_lock_configuration == null || contains(["GOVERNANCE", "COMPLIANCE"], try(var.object_lock_configuration.mode, "GOVERNANCE"))
    error_message = "object_lock_configuration.mode must be either 'GOVERNANCE' or 'COMPLIANCE'."
  }
}

variable "policy_json" {
  description = "Additional bucket policy JSON merged with the always-on DenyInsecureTransport statement."
  type        = string
  default     = null
}

variable "tags" {
  description = "Tags applied to every resource created by this module."
  type        = map(string)
  default     = {}
}
