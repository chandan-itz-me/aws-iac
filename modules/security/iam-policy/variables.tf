variable "name" {
  description = "Name of the IAM policy. Used as the name prefix when use_name_prefix is true."
  type        = string
}

variable "use_name_prefix" {
  description = "Whether to treat name as a prefix and let AWS generate a unique suffix."
  type        = bool
  default     = false
}

variable "path" {
  description = "Path under which the policy is created."
  type        = string
  default     = "/"
}

variable "description" {
  description = "Description of the IAM policy."
  type        = string
  default     = null
}

variable "policy_json" {
  description = "Complete policy as a JSON string. When set, the structured statements input is ignored."
  type        = string
  default     = null
}

variable "statements" {
  description = "Structured policy statements rendered into a policy document when policy_json is not set."
  type = list(object({
    sid            = optional(string)
    effect         = optional(string, "Allow")
    actions        = optional(list(string), [])
    not_actions    = optional(list(string), [])
    resources      = optional(list(string), [])
    not_resources  = optional(list(string), [])
    principals     = optional(list(object({ type = string, identifiers = list(string) })), [])
    not_principals = optional(list(object({ type = string, identifiers = list(string) })), [])
    conditions     = optional(list(object({ test = string, variable = string, values = list(string) })), [])
  }))
  default = []

  validation {
    condition     = alltrue([for s in var.statements : contains(["Allow", "Deny"], coalesce(s.effect, "Allow"))])
    error_message = "Every statement effect must be either 'Allow' or 'Deny'."
  }
}

variable "role_names" {
  description = "Names of IAM roles to attach the policy to."
  type        = list(string)
  default     = []
}

variable "user_names" {
  description = "Names of IAM users to attach the policy to."
  type        = list(string)
  default     = []
}

variable "group_names" {
  description = "Names of IAM groups to attach the policy to."
  type        = list(string)
  default     = []
}

variable "tags" {
  description = "Tags applied to every resource created by this module."
  type        = map(string)
  default     = {}
}
