variable "name" {
  description = "Name prefix applied to the peering connection and its accepter."
  type        = string
}

variable "vpc_id" {
  description = "ID of the requester VPC."
  type        = string
}

variable "peer_vpc_id" {
  description = "ID of the accepter VPC."
  type        = string
}

variable "peer_owner_id" {
  description = "AWS account ID that owns the accepter VPC. Leave null for same-account peering."
  type        = string
  default     = null
}

variable "peer_region" {
  description = "Region of the accepter VPC. Leave null for same-region peering. Setting it requires auto_accept to be false."
  type        = string
  default     = null
}

variable "auto_accept" {
  description = "Whether the requester automatically accepts the peering. Only valid for same-account, same-region peerings."
  type        = bool
  default     = false
}

variable "create_accepter" {
  description = "Whether to manage the accepter side of the peering with the provider configured for this module. Only enable it when that provider can act on the accepter VPC."
  type        = bool
  default     = false
}

variable "accepter_auto_accept" {
  description = "Whether the accepter resource accepts the peering request."
  type        = bool
  default     = true
}

variable "requester_options" {
  description = "DNS resolution options applied to the requester side. Null leaves the AWS defaults in place."
  type = object({
    allow_remote_vpc_dns_resolution = optional(bool, false)
  })
  default = null
}

variable "accepter_options" {
  description = "DNS resolution options applied to the accepter side. Only settable when the peering is managed from the accepter account."
  type = object({
    allow_remote_vpc_dns_resolution = optional(bool, false)
  })
  default = null
}

variable "routes" {
  description = "Routes pointing at the peering connection, keyed by a stable name. Each entry must set exactly one destination."
  type = map(object({
    route_table_id              = string
    destination_cidr_block      = optional(string)
    destination_ipv6_cidr_block = optional(string)
  }))
  default = {}

  validation {
    condition = alltrue([
      for r in var.routes :
      length([for d in [r.destination_cidr_block, r.destination_ipv6_cidr_block] : d if d != null]) == 1
    ])
    error_message = "Each route must set exactly one of destination_cidr_block or destination_ipv6_cidr_block."
  }
}

variable "tags" {
  description = "Tags applied to every resource created by this module."
  type        = map(string)
  default     = {}
}
