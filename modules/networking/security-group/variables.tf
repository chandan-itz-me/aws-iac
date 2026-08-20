variable "name" {
  description = "Name of the security group, also used as the prefix for rule Name tags."
  type        = string
}

variable "use_name_prefix" {
  description = "Whether to create the security group with a generated name prefixed by '<name>-' instead of an exact name."
  type        = bool
  default     = false
}

variable "description" {
  description = "Description of the security group. Changing it forces replacement."
  type        = string
  default     = "Managed by Terraform"
}

variable "vpc_id" {
  description = "ID of the VPC the security group is created in."
  type        = string
}

variable "create_before_destroy" {
  description = "Whether the security group is created before the old one is destroyed. Recommended when the group is referenced by long-lived resources."
  type        = bool
  default     = true
}

variable "revoke_rules_on_delete" {
  description = "Whether to revoke all rules before deleting the security group, which unblocks deletion when the group is still referenced."
  type        = bool
  default     = false
}

variable "ingress_rules" {
  description = "Ingress rules keyed by a stable name. Each rule must specify exactly one of cidr_ipv4, cidr_ipv6, prefix_list_id or referenced_security_group_id."
  type = map(object({
    description                  = optional(string)
    from_port                    = optional(number)
    to_port                      = optional(number)
    ip_protocol                  = string
    cidr_ipv4                    = optional(string)
    cidr_ipv6                    = optional(string)
    prefix_list_id               = optional(string)
    referenced_security_group_id = optional(string)
    tags                         = optional(map(string), {})
  }))
  default = {}

  validation {
    condition = alltrue([
      for r in var.ingress_rules :
      length([for s in [r.cidr_ipv4, r.cidr_ipv6, r.prefix_list_id, r.referenced_security_group_id] : s if s != null]) == 1
    ])
    error_message = "Each ingress rule must set exactly one of cidr_ipv4, cidr_ipv6, prefix_list_id or referenced_security_group_id."
  }

  validation {
    condition = alltrue([
      for r in var.ingress_rules :
      r.ip_protocol != "-1" || (r.from_port == null && r.to_port == null)
    ])
    error_message = "Ingress rules using ip_protocol '-1' must not set from_port or to_port."
  }
}

variable "egress_rules" {
  description = "Egress rules keyed by a stable name. Each rule must specify exactly one of cidr_ipv4, cidr_ipv6, prefix_list_id or referenced_security_group_id."
  type = map(object({
    description                  = optional(string)
    from_port                    = optional(number)
    to_port                      = optional(number)
    ip_protocol                  = string
    cidr_ipv4                    = optional(string)
    cidr_ipv6                    = optional(string)
    prefix_list_id               = optional(string)
    referenced_security_group_id = optional(string)
    tags                         = optional(map(string), {})
  }))
  default = {}

  validation {
    condition = alltrue([
      for r in var.egress_rules :
      length([for s in [r.cidr_ipv4, r.cidr_ipv6, r.prefix_list_id, r.referenced_security_group_id] : s if s != null]) == 1
    ])
    error_message = "Each egress rule must set exactly one of cidr_ipv4, cidr_ipv6, prefix_list_id or referenced_security_group_id."
  }

  validation {
    condition = alltrue([
      for r in var.egress_rules :
      r.ip_protocol != "-1" || (r.from_port == null && r.to_port == null)
    ])
    error_message = "Egress rules using ip_protocol '-1' must not set from_port or to_port."
  }
}

variable "default_egress_all" {
  description = "Whether to add an allow-all IPv4 egress rule under the key 'allow_all_ipv4'."
  type        = bool
  default     = false
}

variable "tags" {
  description = "Tags applied to every resource created by this module."
  type        = map(string)
  default     = {}
}
