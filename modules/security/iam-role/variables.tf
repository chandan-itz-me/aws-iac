variable "name" {
  description = "Name of the IAM role. Used as the name prefix when use_name_prefix is true."
  type        = string
}

variable "use_name_prefix" {
  description = "Whether to treat name as a prefix and let AWS generate a unique suffix."
  type        = bool
  default     = false
}

variable "path" {
  description = "Path under which the role and instance profile are created."
  type        = string
  default     = "/"
}

variable "description" {
  description = "Description of the IAM role."
  type        = string
  default     = null
}

variable "max_session_duration" {
  description = "Maximum session duration in seconds for the role. Valid range: 3600 to 43200."
  type        = number
  default     = 3600

  validation {
    condition     = var.max_session_duration >= 3600 && var.max_session_duration <= 43200
    error_message = "max_session_duration must be between 3600 and 43200 seconds."
  }
}

variable "permissions_boundary" {
  description = "ARN of the policy used as the permissions boundary for the role."
  type        = string
  default     = null
}

variable "force_detach_policies" {
  description = "Whether to force detach any attached policies before destroying the role."
  type        = bool
  default     = false
}

variable "assume_role_policy_json" {
  description = "Complete assume role policy as a JSON string. When set, the structured trust inputs are ignored."
  type        = string
  default     = null
}

variable "assume_role_actions" {
  description = "STS actions granted to service and AWS principals in the generated trust policy."
  type        = list(string)
  default     = ["sts:AssumeRole"]
}

variable "assume_role_federated_actions" {
  description = "STS actions granted to federated principals in the generated trust policy."
  type        = list(string)
  default     = ["sts:AssumeRoleWithSAML"]
}

variable "trusted_service_principals" {
  description = "AWS service principals allowed to assume the role, for example ec2.amazonaws.com."
  type        = list(string)
  default     = []
}

variable "trusted_aws_principals" {
  description = "AWS principals allowed to assume the role. Accepts IAM ARNs or bare 12-digit account ids."
  type        = list(string)
  default     = []
}

variable "trusted_federated_principals" {
  description = "Federated principals, such as SAML provider ARNs, allowed to assume the role."
  type        = list(string)
  default     = []
}

variable "oidc_trust" {
  description = "OIDC web identity trust configuration covering EKS IRSA and GitHub Actions. condition_test applies to the subject claim."
  type = object({
    provider_arn   = string
    audiences      = optional(list(string), [])
    subjects       = optional(list(string), [])
    condition_test = optional(string, "StringEquals")
  })
  default = null

  validation {
    condition     = var.oidc_trust == null || contains(["StringEquals", "StringLike"], try(var.oidc_trust.condition_test, "StringEquals"))
    error_message = "oidc_trust.condition_test must be either 'StringEquals' or 'StringLike'."
  }
}

variable "assume_role_conditions" {
  description = "Additional condition blocks applied to every generated trust policy statement."
  type = list(object({
    test     = string
    variable = string
    values   = list(string)
  }))
  default = []
}

variable "managed_policy_arns" {
  description = "ARNs of managed policies to attach to the role."
  type        = list(string)
  default     = []
}

variable "inline_policies" {
  description = "Inline policies to attach to the role, keyed by policy name with a JSON policy document as the value."
  type        = map(string)
  default     = {}
}

variable "create_instance_profile" {
  description = "Whether to create an instance profile for the role."
  type        = bool
  default     = false
}

variable "tags" {
  description = "Tags applied to every resource created by this module."
  type        = map(string)
  default     = {}
}
