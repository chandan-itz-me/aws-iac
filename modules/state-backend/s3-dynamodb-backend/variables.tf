variable "name" {
  description = "Name prefix applied to the state bucket, lock table, KMS alias and runner policy."
  type        = string
}

variable "bucket_name" {
  description = "Explicit name of the state bucket. Leave null to generate a name from bucket_prefix."
  type        = string
  default     = null
}

variable "bucket_prefix" {
  description = "Prefix used to generate the state bucket name when bucket_name is null."
  type        = string
  default     = null
}

variable "force_destroy" {
  description = "Whether the state bucket can be destroyed while it still contains objects."
  type        = bool
  default     = false
}

variable "sse_algorithm" {
  description = "Server-side encryption algorithm for the state bucket. Valid values: AES256, aws:kms."
  type        = string
  default     = "AES256"

  validation {
    condition     = contains(["AES256", "aws:kms"], var.sse_algorithm)
    error_message = "sse_algorithm must be 'AES256' or 'aws:kms'."
  }
}

variable "create_kms_key" {
  description = "Whether to create a customer managed KMS key for the state bucket and lock table."
  type        = bool
  default     = false
}

variable "kms_key_arn" {
  description = "ARN of an existing KMS key to use when create_kms_key is false."
  type        = string
  default     = null
}

variable "kms_alias_name" {
  description = "Alias assigned to the created KMS key. Defaults to alias/<name>-tfstate."
  type        = string
  default     = null

  validation {
    condition     = var.kms_alias_name == null || startswith(coalesce(var.kms_alias_name, "alias/"), "alias/")
    error_message = "kms_alias_name must start with 'alias/'."
  }
}

variable "noncurrent_version_expiration_days" {
  description = "Number of days after which noncurrent state object versions are deleted."
  type        = number
  default     = 90
}

variable "logging_target_bucket" {
  description = "Name of an existing bucket to receive server access logs. Logging is disabled when null."
  type        = string
  default     = null
}

variable "logging_target_prefix" {
  description = "Key prefix used for delivered server access logs."
  type        = string
  default     = null
}

variable "object_lock_enabled" {
  description = "Whether to enable S3 Object Lock on the state bucket. Cannot be changed after creation."
  type        = bool
  default     = false
}

variable "object_lock_mode" {
  description = "Default object lock retention mode. Valid values: GOVERNANCE, COMPLIANCE. Leave null to enable object lock without a default retention rule."
  type        = string
  default     = null

  validation {
    condition     = var.object_lock_mode == null || contains(["GOVERNANCE", "COMPLIANCE"], coalesce(var.object_lock_mode, "GOVERNANCE"))
    error_message = "object_lock_mode must be 'GOVERNANCE' or 'COMPLIANCE'."
  }
}

variable "object_lock_days" {
  description = "Default object lock retention period in days. Mutually exclusive with object_lock_years."
  type        = number
  default     = null
}

variable "object_lock_years" {
  description = "Default object lock retention period in years. Mutually exclusive with object_lock_days."
  type        = number
  default     = null
}

variable "additional_bucket_policy_json" {
  description = "Additional IAM policy document JSON merged into the generated state bucket policy."
  type        = string
  default     = null
}

variable "create_dynamodb_table" {
  description = "Whether to create the DynamoDB state lock table. Set to false when relying on S3 native locking."
  type        = bool
  default     = true
}

variable "dynamodb_table_name" {
  description = "Name of the state lock table. Defaults to <name>-tflock."
  type        = string
  default     = null
}

variable "dynamodb_billing_mode" {
  description = "Billing mode of the lock table. Valid values: PAY_PER_REQUEST, PROVISIONED."
  type        = string
  default     = "PAY_PER_REQUEST"

  validation {
    condition     = contains(["PAY_PER_REQUEST", "PROVISIONED"], var.dynamodb_billing_mode)
    error_message = "dynamodb_billing_mode must be 'PAY_PER_REQUEST' or 'PROVISIONED'."
  }
}

variable "dynamodb_read_capacity" {
  description = "Provisioned read capacity units, used only when billing mode is PROVISIONED."
  type        = number
  default     = 5
}

variable "dynamodb_write_capacity" {
  description = "Provisioned write capacity units, used only when billing mode is PROVISIONED."
  type        = number
  default     = 5
}

variable "dynamodb_deletion_protection_enabled" {
  description = "Whether deletion protection is enabled on the lock table."
  type        = bool
  default     = true
}

variable "point_in_time_recovery_enabled" {
  description = "Whether point-in-time recovery is enabled on the lock table."
  type        = bool
  default     = true
}

variable "create_runner_policy" {
  description = "Whether to create a managed IAM policy granting the permissions a Terraform runner needs to use this backend."
  type        = bool
  default     = false
}

variable "runner_policy_name" {
  description = "Name of the runner IAM policy. Defaults to <name>-tfstate-runner."
  type        = string
  default     = null
}

variable "state_key_prefix" {
  description = "Key prefix the runner policy is scoped to. All keys in the bucket are allowed when null."
  type        = string
  default     = null
}

variable "state_key" {
  description = "State file key reported in the backend_config output."
  type        = string
  default     = "terraform.tfstate"
}

variable "tags" {
  description = "Tags applied to every resource created by this module."
  type        = map(string)
  default     = {}
}
