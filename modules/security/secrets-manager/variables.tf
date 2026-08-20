variable "name" {
  description = "Name of the secret. Used as the name prefix when use_name_prefix is true."
  type        = string
}

variable "use_name_prefix" {
  description = "Whether to treat name as a prefix and let AWS generate a unique suffix."
  type        = bool
  default     = false
}

variable "description" {
  description = "Description of the secret."
  type        = string
  default     = null
}

variable "kms_key_id" {
  description = "ID or ARN of the KMS key used to encrypt the secret. Defaults to the AWS managed key."
  type        = string
  default     = null
}

variable "recovery_window_in_days" {
  description = "Number of days before a deleted secret is permanently removed. Use 0 to delete immediately."
  type        = number
  default     = 30
}

variable "force_overwrite_replica_secret" {
  description = "Whether to overwrite a secret with the same name in a replica region."
  type        = bool
  default     = false
}

variable "replicas" {
  description = "Regions the secret is replicated to, with an optional KMS key per region."
  type = list(object({
    region     = string
    kms_key_id = optional(string)
  }))
  default = []
}

variable "secret_string" {
  description = "Literal secret value stored in the initial secret version."
  type        = string
  default     = null
  sensitive   = true
}

variable "secret_map" {
  description = "Key value pairs stored as a JSON encoded secret version."
  type        = map(string)
  default     = null
  sensitive   = true
}

variable "generate_secret_string" {
  description = "Whether to generate a random secret value instead of supplying one."
  type        = bool
  default     = false
}

variable "generated_secret_key" {
  description = "JSON key the generated secret value is stored under."
  type        = string
  default     = "password"
}

variable "generated_secret_length" {
  description = "Length of the generated secret value."
  type        = number
  default     = 32
}

variable "generated_secret_override_special" {
  description = "Set of special characters allowed in the generated secret value."
  type        = string
  default     = "!#$%&*()-_=+[]{}<>:?"
}

variable "generated_secret_min_upper" {
  description = "Minimum number of uppercase characters in the generated secret value."
  type        = number
  default     = 1
}

variable "generated_secret_min_lower" {
  description = "Minimum number of lowercase characters in the generated secret value."
  type        = number
  default     = 1
}

variable "generated_secret_min_numeric" {
  description = "Minimum number of numeric characters in the generated secret value."
  type        = number
  default     = 1
}

variable "generated_secret_min_special" {
  description = "Minimum number of special characters in the generated secret value."
  type        = number
  default     = 1
}

variable "ignore_secret_changes" {
  description = "Whether Terraform should seed the secret value once and then ignore out-of-band changes to it."
  type        = bool
  default     = false
}

variable "policy_json" {
  description = "Additional resource policy as a JSON string, merged into the generated secret policy."
  type        = string
  default     = null
}

variable "policy_principals" {
  description = "Principals granted access to the secret. Accepts IAM ARNs or bare 12-digit account ids."
  type        = list(string)
  default     = []
}

variable "policy_actions" {
  description = "Actions granted to policy_principals in the generated secret policy."
  type        = list(string)
  default     = ["secretsmanager:GetSecretValue"]
}

variable "block_public_policy" {
  description = "Whether to reject resource policies that grant public access to the secret."
  type        = bool
  default     = true
}

variable "enable_rotation" {
  description = "Whether to configure automatic rotation of the secret."
  type        = bool
  default     = false
}

variable "rotation_lambda_arn" {
  description = "ARN of the Lambda function that performs rotation. Required when enable_rotation is true."
  type        = string
  default     = null
}

variable "rotation_rules" {
  description = "Rotation schedule for the secret. Set either automatically_after_days or schedule_expression."
  type = object({
    automatically_after_days = optional(number)
    schedule_expression      = optional(string)
    duration                 = optional(string)
  })
  default = {}
}

variable "rotate_immediately" {
  description = "Whether to rotate the secret immediately after rotation is configured."
  type        = bool
  default     = true
}

variable "tags" {
  description = "Tags applied to every resource created by this module."
  type        = map(string)
  default     = {}
}
