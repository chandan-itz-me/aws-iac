variable "name" {
  description = "Domain name of the hosted zone. Also used as the Name tag and health check name prefix."
  type        = string
}

variable "create_zone" {
  description = "Whether to create the hosted zone. Set to false to manage records in an existing zone identified by zone_id."
  type        = bool
  default     = true
}

variable "zone_id" {
  description = "ID of an existing hosted zone to manage records in. Required when create_zone is false."
  type        = string
  default     = null
}

variable "comment" {
  description = "Comment attached to the hosted zone."
  type        = string
  default     = "Managed by Terraform"
}

variable "force_destroy" {
  description = "Whether records not managed by Terraform are destroyed along with the zone."
  type        = bool
  default     = false
}

variable "vpc_associations" {
  description = "VPCs associated with the zone. Supplying at least one entry makes the hosted zone private."
  type = list(object({
    vpc_id     = string
    vpc_region = optional(string)
  }))
  default = []
}

variable "records" {
  description = "Records keyed by a stable name. Set either ttl plus records for a standard record, or an alias block. Routing policies require set_identifier."
  type = map(object({
    name             = string
    type             = string
    ttl              = optional(number)
    records          = optional(list(string))
    set_identifier   = optional(string)
    health_check_id  = optional(string)
    health_check_key = optional(string)
    allow_overwrite  = optional(bool, false)
    alias = optional(object({
      name                   = string
      zone_id                = string
      evaluate_target_health = optional(bool, false)
    }))
    weighted_routing_policy = optional(object({
      weight = number
    }))
    latency_routing_policy = optional(object({
      region = string
    }))
    failover_routing_policy = optional(object({
      type = string
    }))
    geolocation_routing_policy = optional(object({
      continent   = optional(string)
      country     = optional(string)
      subdivision = optional(string)
    }))
    multivalue_answer_routing_policy = optional(bool)
  }))
  default = {}

  validation {
    condition = alltrue([
      for r in var.records :
      contains(["A", "AAAA", "CAA", "CNAME", "DS", "MX", "NAPTR", "NS", "PTR", "SOA", "SPF", "SRV", "TXT"], r.type)
    ])
    error_message = "Each record type must be a valid Route 53 record type."
  }

  validation {
    condition = alltrue([
      for r in var.records :
      r.alias != null ? r.ttl == null && r.records == null : r.ttl != null && r.records != null
    ])
    error_message = "Each record must set either an alias block or both ttl and records, never both."
  }

  validation {
    condition = alltrue([
      for r in var.records :
      r.failover_routing_policy == null || contains(["PRIMARY", "SECONDARY"], try(r.failover_routing_policy.type, ""))
    ])
    error_message = "failover_routing_policy.type must be either PRIMARY or SECONDARY."
  }
}

variable "health_checks" {
  description = "Health checks keyed by a stable name. Records may reference an entry through health_check_key."
  type = map(object({
    type               = string
    fqdn               = optional(string)
    ip_address         = optional(string)
    port               = optional(number)
    resource_path      = optional(string)
    search_string      = optional(string)
    failure_threshold  = optional(number, 3)
    request_interval   = optional(number, 30)
    measure_latency    = optional(bool, false)
    invert_healthcheck = optional(bool, false)
    enable_sni         = optional(bool)
    tags               = optional(map(string), {})
  }))
  default = {}

  validation {
    condition = alltrue([
      for h in var.health_checks :
      contains(["HTTP", "HTTPS", "HTTP_STR_MATCH", "HTTPS_STR_MATCH", "TCP", "CALCULATED", "CLOUDWATCH_METRIC", "RECOVERY_CONTROL"], h.type)
    ])
    error_message = "Each health check type must be a valid Route 53 health check type."
  }
}

variable "tags" {
  description = "Tags applied to every resource created by this module."
  type        = map(string)
  default     = {}
}
