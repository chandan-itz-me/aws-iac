variable "name" {
  description = "Name prefix applied to the load balancer and all associated resources."
  type        = string
}

variable "load_balancer_type" {
  description = "Type of load balancer to create. Valid values: application, network."
  type        = string
  default     = "application"

  validation {
    condition     = contains(["application", "network"], var.load_balancer_type)
    error_message = "load_balancer_type must be either 'application' or 'network'."
  }
}

variable "internal" {
  description = "Whether the load balancer is internal (no public IP addresses). Set to false explicitly to expose it to the internet."
  type        = bool
  default     = true
}

variable "vpc_id" {
  description = "VPC in which target groups are created. Used when a target group does not specify its own vpc_id."
  type        = string
  default     = null
}

variable "subnet_ids" {
  description = "Subnet IDs to attach the load balancer to. Ignored when subnet_mappings is set."
  type        = list(string)
  default     = []
}

variable "subnet_mappings" {
  description = "Subnet mappings used instead of subnet_ids, typically for network load balancers requiring static or Elastic IP addresses."
  type = list(object({
    subnet_id            = string
    allocation_id        = optional(string)
    private_ipv4_address = optional(string)
    ipv6_address         = optional(string)
  }))
  default = []
}

variable "security_group_ids" {
  description = "Security groups attached to the load balancer. Only applied to application load balancers."
  type        = list(string)
  default     = []
}

variable "ip_address_type" {
  description = "Address scheme of the load balancer. Valid values: ipv4, dualstack, dualstack-without-public-ipv4."
  type        = string
  default     = "ipv4"

  validation {
    condition     = contains(["ipv4", "dualstack", "dualstack-without-public-ipv4"], var.ip_address_type)
    error_message = "ip_address_type must be one of ipv4, dualstack or dualstack-without-public-ipv4."
  }
}

variable "enable_deletion_protection" {
  description = "Whether deletion protection is enabled on the load balancer."
  type        = bool
  default     = true
}

variable "enable_cross_zone_load_balancing" {
  description = "Whether cross-zone load balancing is enabled."
  type        = bool
  default     = true
}

variable "idle_timeout" {
  description = "Connection idle timeout in seconds. Application load balancers only."
  type        = number
  default     = 60
}

variable "drop_invalid_header_fields" {
  description = "Whether HTTP headers with invalid fields are removed before reaching targets. Application load balancers only."
  type        = bool
  default     = true
}

variable "enable_http2" {
  description = "Whether HTTP/2 is enabled. Application load balancers only."
  type        = bool
  default     = true
}

variable "preserve_host_header" {
  description = "Whether the Host header of the incoming request is preserved. Application load balancers only."
  type        = bool
  default     = false
}

variable "desync_mitigation_mode" {
  description = "How the load balancer handles requests that pose a desync security risk. Valid values: monitor, defensive, strictest."
  type        = string
  default     = "defensive"

  validation {
    condition     = contains(["monitor", "defensive", "strictest"], var.desync_mitigation_mode)
    error_message = "desync_mitigation_mode must be one of monitor, defensive or strictest."
  }
}

variable "enable_waf_fail_open" {
  description = "Whether to forward requests to targets if the load balancer cannot reach AWS WAF. Application load balancers only."
  type        = bool
  default     = false
}

variable "xff_header_processing_mode" {
  description = "How the X-Forwarded-For header is handled. Valid values: append, preserve, remove."
  type        = string
  default     = "append"

  validation {
    condition     = contains(["append", "preserve", "remove"], var.xff_header_processing_mode)
    error_message = "xff_header_processing_mode must be one of append, preserve or remove."
  }
}

variable "enforce_security_group_inbound_rules_on_private_link_traffic" {
  description = "Whether inbound security group rules apply to PrivateLink traffic. Network load balancers only. Valid values: on, off."
  type        = string
  default     = null

  validation {
    condition     = var.enforce_security_group_inbound_rules_on_private_link_traffic == null ? true : contains(["on", "off"], var.enforce_security_group_inbound_rules_on_private_link_traffic)
    error_message = "enforce_security_group_inbound_rules_on_private_link_traffic must be 'on' or 'off'."
  }
}

variable "access_logs" {
  description = "S3 destination for load balancer access logs. The bucket policy must already allow the ELB log delivery principal."
  type = object({
    bucket  = string
    prefix  = optional(string)
    enabled = optional(bool, true)
  })
  default = null
}

variable "connection_logs" {
  description = "S3 destination for load balancer connection logs. Application load balancers only."
  type = object({
    bucket  = string
    prefix  = optional(string)
    enabled = optional(bool, true)
  })
  default = null
}

variable "default_ssl_policy" {
  description = "SSL policy applied to HTTPS and TLS listeners that do not specify their own. Must be a TLS 1.2 or newer policy."
  type        = string
  default     = "ELBSecurityPolicy-TLS13-1-2-2021-06"
}

variable "target_groups" {
  description = "Target groups to create, keyed by a short logical name that is also used as the name suffix."
  type = map(object({
    name                              = optional(string)
    port                              = optional(number)
    protocol                          = optional(string)
    protocol_version                  = optional(string)
    target_type                       = optional(string, "instance")
    vpc_id                            = optional(string)
    deregistration_delay              = optional(number, 300)
    slow_start                        = optional(number)
    load_balancing_algorithm_type     = optional(string)
    load_balancing_cross_zone_enabled = optional(string)
    preserve_client_ip                = optional(string)
    proxy_protocol_v2                 = optional(bool)
    connection_termination            = optional(bool)
    ip_address_type                   = optional(string)
    health_check = optional(object({
      enabled             = optional(bool, true)
      healthy_threshold   = optional(number)
      unhealthy_threshold = optional(number)
      interval            = optional(number)
      matcher             = optional(string)
      path                = optional(string)
      port                = optional(string, "traffic-port")
      protocol            = optional(string)
      timeout             = optional(number)
    }))
    stickiness = optional(object({
      enabled         = optional(bool, true)
      type            = string
      cookie_duration = optional(number)
      cookie_name     = optional(string)
    }))
  }))
  default = {}
}

variable "target_group_attachments" {
  description = "Static target registrations, keyed by an arbitrary logical name."
  type = map(object({
    target_group_key  = string
    target_id         = string
    port              = optional(number)
    availability_zone = optional(string)
  }))
  default = {}
}

variable "listeners" {
  description = "Listeners to create, keyed by a short logical name. target_group_key refers to a key in target_groups."
  type = map(object({
    port            = number
    protocol        = string
    ssl_policy      = optional(string)
    certificate_arn = optional(string)
    alpn_policy     = optional(string)
    default_action = object({
      type             = string
      target_group_key = optional(string)
      target_group_arn = optional(string)
      forward = optional(object({
        target_groups = list(object({
          target_group_key = optional(string)
          arn              = optional(string)
          weight           = optional(number)
        }))
        stickiness = optional(object({
          enabled  = optional(bool, true)
          duration = number
        }))
      }))
      redirect = optional(object({
        host        = optional(string, "#{host}")
        path        = optional(string, "/#{path}")
        port        = optional(string, "443")
        protocol    = optional(string, "HTTPS")
        query       = optional(string, "#{query}")
        status_code = optional(string, "HTTP_301")
      }))
      fixed_response = optional(object({
        content_type = string
        message_body = optional(string)
        status_code  = optional(string, "200")
      }))
      authenticate_cognito = optional(object({
        user_pool_arn                       = string
        user_pool_client_id                 = string
        user_pool_domain                    = string
        session_cookie_name                 = optional(string)
        session_timeout                     = optional(number)
        scope                               = optional(string)
        on_unauthenticated_request          = optional(string, "authenticate")
        authentication_request_extra_params = optional(map(string))
      }))
      authenticate_oidc = optional(object({
        issuer                              = string
        authorization_endpoint              = string
        token_endpoint                      = string
        user_info_endpoint                  = string
        client_id                           = string
        client_secret                       = string
        session_cookie_name                 = optional(string)
        session_timeout                     = optional(number)
        scope                               = optional(string)
        on_unauthenticated_request          = optional(string, "authenticate")
        authentication_request_extra_params = optional(map(string))
      }))
    })
  }))
  default = {}
}

variable "listener_certificates" {
  description = "Additional certificates attached to existing listeners, keyed by an arbitrary logical name."
  type = map(object({
    listener_key    = string
    certificate_arn = string
  }))
  default = {}
}

variable "listener_rules" {
  description = "Listener rules to create, keyed by an arbitrary logical name."
  type = map(object({
    listener_key = string
    priority     = number
    conditions = list(object({
      path_patterns        = optional(list(string))
      host_headers         = optional(list(string))
      http_request_methods = optional(list(string))
      source_ips           = optional(list(string))
      http_header = optional(object({
        name   = string
        values = list(string)
      }))
      query_strings = optional(list(object({
        key   = optional(string)
        value = string
      })))
    }))
    action = object({
      type             = string
      target_group_key = optional(string)
      target_group_arn = optional(string)
      forward = optional(object({
        target_groups = list(object({
          target_group_key = optional(string)
          arn              = optional(string)
          weight           = optional(number)
        }))
        stickiness = optional(object({
          enabled  = optional(bool, true)
          duration = number
        }))
      }))
      redirect = optional(object({
        host        = optional(string, "#{host}")
        path        = optional(string, "/#{path}")
        port        = optional(string, "443")
        protocol    = optional(string, "HTTPS")
        query       = optional(string, "#{query}")
        status_code = optional(string, "HTTP_301")
      }))
      fixed_response = optional(object({
        content_type = string
        message_body = optional(string)
        status_code  = optional(string, "200")
      }))
    })
  }))
  default = {}
}

variable "tags" {
  description = "Tags applied to every resource created by this module."
  type        = map(string)
  default     = {}
}
