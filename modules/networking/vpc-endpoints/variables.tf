variable "name" {
  description = "Name prefix applied to every endpoint created by this module."
  type        = string
}

variable "vpc_id" {
  description = "ID of the VPC the endpoints are created in."
  type        = string
}

variable "gateway_endpoints" {
  description = "Gateway endpoints keyed by service short name, such as s3 or dynamodb. Each entry may override the route tables, supply a policy document and add tags."
  type = map(object({
    service         = optional(string)
    service_name    = optional(string)
    route_table_ids = optional(list(string), [])
    policy          = optional(string)
    tags            = optional(map(string), {})
  }))
  default = {}

  validation {
    condition = alltrue([
      for k, e in var.gateway_endpoints :
      contains(["s3", "dynamodb"], coalesce(e.service, k)) || e.service_name != null
    ])
    error_message = "Gateway endpoints are only available for s3 and dynamodb unless a full service_name is supplied."
  }
}

variable "interface_endpoints" {
  description = "Interface endpoints keyed by service short name, such as ssm or ecr.api. Each entry may override subnets, security groups, private DNS, IP address type, policy and tags."
  type = map(object({
    service             = optional(string)
    service_name        = optional(string)
    subnet_ids          = optional(list(string), [])
    security_group_ids  = optional(list(string), [])
    private_dns_enabled = optional(bool)
    ip_address_type     = optional(string)
    dns_record_ip_type  = optional(string)
    policy              = optional(string)
    tags                = optional(map(string), {})
  }))
  default = {}

  validation {
    condition = alltrue([
      for e in var.interface_endpoints :
      e.ip_address_type == null || contains(["ipv4", "ipv6", "dualstack"], coalesce(e.ip_address_type, "ipv4"))
    ])
    error_message = "interface_endpoints[*].ip_address_type must be one of ipv4, ipv6 or dualstack."
  }
}

variable "route_table_ids" {
  description = "Default route table IDs associated with gateway endpoints that do not set their own."
  type        = list(string)
  default     = []
}

variable "subnet_ids" {
  description = "Default subnet IDs used by interface endpoints that do not set their own. Use one private subnet per availability zone."
  type        = list(string)
  default     = []
}

variable "security_group_ids" {
  description = "Default security group IDs attached to interface endpoints that do not set their own."
  type        = list(string)
  default     = []
}

variable "private_dns_enabled" {
  description = "Default private DNS setting for interface endpoints. Individual endpoints may override it."
  type        = bool
  default     = true
}

variable "tags" {
  description = "Tags applied to every resource created by this module."
  type        = map(string)
  default     = {}
}
