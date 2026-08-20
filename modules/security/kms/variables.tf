variable "name" {
  description = "Name applied to the key tags and used to identify the key in the console."
  type        = string
}

variable "description" {
  description = "Description of the KMS key."
  type        = string
  default     = null
}

variable "key_usage" {
  description = "Intended use of the key. Valid values: ENCRYPT_DECRYPT, SIGN_VERIFY, GENERATE_VERIFY_MAC."
  type        = string
  default     = "ENCRYPT_DECRYPT"

  validation {
    condition     = contains(["ENCRYPT_DECRYPT", "SIGN_VERIFY", "GENERATE_VERIFY_MAC"], var.key_usage)
    error_message = "key_usage must be one of ENCRYPT_DECRYPT, SIGN_VERIFY or GENERATE_VERIFY_MAC."
  }
}

variable "customer_master_key_spec" {
  description = "Key spec describing the type of key material, for example SYMMETRIC_DEFAULT or RSA_2048."
  type        = string
  default     = "SYMMETRIC_DEFAULT"
}

variable "deletion_window_in_days" {
  description = "Number of days AWS waits before deleting the key. Valid range: 7 to 30."
  type        = number
  default     = 30

  validation {
    condition     = var.deletion_window_in_days >= 7 && var.deletion_window_in_days <= 30
    error_message = "deletion_window_in_days must be between 7 and 30."
  }
}

variable "enable_key_rotation" {
  description = "Whether to enable automatic annual rotation of the key material."
  type        = bool
  default     = true
}

variable "rotation_period_in_days" {
  description = "Custom rotation period in days. Only applies when enable_key_rotation is true."
  type        = number
  default     = null
}

variable "multi_region" {
  description = "Whether the key is a multi-region primary key."
  type        = bool
  default     = false
}

variable "is_enabled" {
  description = "Whether the key is enabled and usable for cryptographic operations."
  type        = bool
  default     = true
}

variable "bypass_policy_lockout_safety_check" {
  description = "Whether to bypass the key policy lockout safety check."
  type        = bool
  default     = false
}

variable "create_replica" {
  description = "Whether to create a multi-region replica key instead of a primary key."
  type        = bool
  default     = false
}

variable "primary_key_arn" {
  description = "ARN of the multi-region primary key to replicate. Required when create_replica is true."
  type        = string
  default     = null
}

variable "policy_json" {
  description = "Additional key policy as a JSON string, merged into the generated key policy."
  type        = string
  default     = null
}

variable "key_administrators" {
  description = "Principals allowed to administer the key. Accepts IAM ARNs or bare 12-digit account ids."
  type        = list(string)
  default     = []
}

variable "key_users" {
  description = "Principals allowed to use the key for cryptographic operations."
  type        = list(string)
  default     = []
}

variable "key_service_users" {
  description = "Principals allowed to use the key and create grants for AWS services on their behalf."
  type        = list(string)
  default     = []
}

variable "key_symmetric_encryption_users" {
  description = "Principals restricted to symmetric encryption and decryption operations."
  type        = list(string)
  default     = []
}

variable "service_principals" {
  description = "AWS service principals granted use of the key, optionally scoped by source ARN or calling service."
  type = list(object({
    name        = string
    actions     = optional(list(string), ["kms:Encrypt", "kms:Decrypt", "kms:ReEncrypt*", "kms:GenerateDataKey*", "kms:DescribeKey"])
    source_arn  = optional(string)
    via_service = optional(string)
  }))
  default = []
}

variable "aliases" {
  description = "Aliases for the key. The 'alias/' prefix is added when omitted."
  type        = list(string)
  default     = []
}

variable "grants" {
  description = "KMS grants to create, keyed by grant name."
  type = map(object({
    grantee_principal     = string
    operations            = list(string)
    retiring_principal    = optional(string)
    grant_creation_tokens = optional(list(string))
    retire_on_delete      = optional(bool, false)
    constraints = optional(object({
      encryption_context_equals = optional(map(string))
      encryption_context_subset = optional(map(string))
    }))
  }))
  default = {}
}

variable "tags" {
  description = "Tags applied to every resource created by this module."
  type        = map(string)
  default     = {}
}
