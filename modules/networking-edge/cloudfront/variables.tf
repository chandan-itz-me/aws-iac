variable "name" {
  description = "Name prefix applied to the distribution and its associated policies."
  type        = string
}

variable "enabled" {
  description = "Whether the distribution accepts end user requests."
  type        = bool
  default     = true
}

variable "comment" {
  description = "Comment attached to the distribution. Defaults to the module name."
  type        = string
  default     = null
}

variable "aliases" {
  description = "Alternate domain names served by the distribution. Requires acm_certificate_arn."
  type        = list(string)
  default     = []
}

variable "default_root_object" {
  description = "Object returned when a viewer requests the root URL."
  type        = string
  default     = null
}

variable "price_class" {
  description = "Price class of the distribution. Valid values: PriceClass_All, PriceClass_200, PriceClass_100."
  type        = string
  default     = "PriceClass_100"

  validation {
    condition     = contains(["PriceClass_All", "PriceClass_200", "PriceClass_100"], var.price_class)
    error_message = "price_class must be one of PriceClass_All, PriceClass_200 or PriceClass_100."
  }
}

variable "http_version" {
  description = "Maximum HTTP version supported. Valid values: http1.1, http2, http2and3, http3."
  type        = string
  default     = "http2and3"

  validation {
    condition     = contains(["http1.1", "http2", "http2and3", "http3"], var.http_version)
    error_message = "http_version must be one of http1.1, http2, http2and3 or http3."
  }
}

variable "is_ipv6_enabled" {
  description = "Whether IPv6 is enabled for the distribution."
  type        = bool
  default     = true
}

variable "web_acl_id" {
  description = "ARN of the WAFv2 web ACL (or ID of a WAF Classic web ACL) to associate with the distribution."
  type        = string
  default     = null
}

variable "retain_on_delete" {
  description = "Whether to disable rather than delete the distribution on destroy."
  type        = bool
  default     = false
}

variable "wait_for_deployment" {
  description = "Whether Terraform waits for the distribution to reach the Deployed state."
  type        = bool
  default     = true
}

variable "origins" {
  description = "Origins to attach to the distribution, keyed by origin id."
  type = map(object({
    domain_name                      = string
    origin_path                      = optional(string)
    connection_attempts              = optional(number)
    connection_timeout               = optional(number)
    origin_access_control_id         = optional(string)
    use_module_origin_access_control = optional(bool, false)
    custom_headers                   = optional(map(string), {})
    custom_origin_config = optional(object({
      http_port                = optional(number, 80)
      https_port               = optional(number, 443)
      origin_protocol_policy   = optional(string, "https-only")
      origin_ssl_protocols     = optional(list(string), ["TLSv1.2"])
      origin_keepalive_timeout = optional(number)
      origin_read_timeout      = optional(number)
    }))
    s3_origin_config = optional(object({
      origin_access_identity = string
    }))
    origin_shield = optional(object({
      enabled              = bool
      origin_shield_region = string
    }))
  }))
}

variable "origin_groups" {
  description = "Origin groups keyed by origin group id, referencing keys from origins for failover."
  type = map(object({
    failover_status_codes = list(number)
    primary_origin_key    = string
    secondary_origin_key  = string
  }))
  default = {}
}

variable "default_cache_behavior" {
  description = "Default cache behavior. Prefer cache_policy_id over the legacy forwarded_values block."
  type = object({
    target_origin_key          = string
    allowed_methods            = optional(list(string), ["GET", "HEAD"])
    cached_methods             = optional(list(string), ["GET", "HEAD"])
    compress                   = optional(bool, true)
    viewer_protocol_policy     = optional(string, "redirect-to-https")
    cache_policy_id            = optional(string)
    origin_request_policy_id   = optional(string)
    response_headers_policy_id = optional(string)
    realtime_log_config_arn    = optional(string)
    field_level_encryption_id  = optional(string)
    smooth_streaming           = optional(bool)
    trusted_key_groups         = optional(list(string))
    trusted_signers            = optional(list(string))
    min_ttl                    = optional(number, 0)
    default_ttl                = optional(number, 86400)
    max_ttl                    = optional(number, 31536000)
    forwarded_values = optional(object({
      query_string              = optional(bool, false)
      query_string_cache_keys   = optional(list(string))
      headers                   = optional(list(string))
      cookies_forward           = optional(string, "none")
      cookies_whitelisted_names = optional(list(string))
    }))
    lambda_function_associations = optional(list(object({
      event_type   = string
      lambda_arn   = string
      include_body = optional(bool, false)
    })), [])
    function_associations = optional(list(object({
      event_type   = string
      function_arn = string
    })), [])
  })
}

variable "ordered_cache_behaviors" {
  description = "Ordered cache behaviors evaluated before the default behavior, in list order."
  type = list(object({
    path_pattern               = string
    target_origin_key          = string
    allowed_methods            = optional(list(string), ["GET", "HEAD"])
    cached_methods             = optional(list(string), ["GET", "HEAD"])
    compress                   = optional(bool, true)
    viewer_protocol_policy     = optional(string, "redirect-to-https")
    cache_policy_id            = optional(string)
    origin_request_policy_id   = optional(string)
    response_headers_policy_id = optional(string)
    realtime_log_config_arn    = optional(string)
    field_level_encryption_id  = optional(string)
    smooth_streaming           = optional(bool)
    trusted_key_groups         = optional(list(string))
    trusted_signers            = optional(list(string))
    min_ttl                    = optional(number, 0)
    default_ttl                = optional(number, 86400)
    max_ttl                    = optional(number, 31536000)
    forwarded_values = optional(object({
      query_string              = optional(bool, false)
      query_string_cache_keys   = optional(list(string))
      headers                   = optional(list(string))
      cookies_forward           = optional(string, "none")
      cookies_whitelisted_names = optional(list(string))
    }))
    lambda_function_associations = optional(list(object({
      event_type   = string
      lambda_arn   = string
      include_body = optional(bool, false)
    })), [])
    function_associations = optional(list(object({
      event_type   = string
      function_arn = string
    })), [])
  }))
  default = []
}

variable "custom_error_responses" {
  description = "Custom error responses returned to viewers."
  type = list(object({
    error_code            = number
    response_code         = optional(number)
    response_page_path    = optional(string)
    error_caching_min_ttl = optional(number)
  }))
  default = []
}

variable "logging_config" {
  description = "Standard access logging destination. The bucket must have ACLs enabled for CloudFront log delivery."
  type = object({
    bucket          = string
    prefix          = optional(string)
    include_cookies = optional(bool, false)
  })
  default = null
}

variable "geo_restriction_type" {
  description = "Geo restriction method. Valid values: none, whitelist, blacklist."
  type        = string
  default     = "none"

  validation {
    condition     = contains(["none", "whitelist", "blacklist"], var.geo_restriction_type)
    error_message = "geo_restriction_type must be one of none, whitelist or blacklist."
  }
}

variable "geo_restriction_locations" {
  description = "ISO 3166-1 alpha-2 country codes applied to the geo restriction."
  type        = list(string)
  default     = []
}

variable "acm_certificate_arn" {
  description = "ARN of an ACM certificate in us-east-1. When null the default CloudFront certificate is used and aliases must be empty."
  type        = string
  default     = null
}

variable "minimum_protocol_version" {
  description = "Minimum TLS version viewers may use. Only applied when acm_certificate_arn is set."
  type        = string
  default     = "TLSv1.2_2021"

  validation {
    condition     = contains(["TLSv1.2_2018", "TLSv1.2_2019", "TLSv1.2_2021"], var.minimum_protocol_version)
    error_message = "minimum_protocol_version must be a TLS 1.2 or newer policy."
  }
}

variable "create_origin_access_control" {
  description = "Whether to create an origin access control for use by S3 origins."
  type        = bool
  default     = false
}

variable "origin_access_control_origin_type" {
  description = "Origin type of the created origin access control. Valid values: s3, mediastore, lambda, mediapackagev2."
  type        = string
  default     = "s3"

  validation {
    condition     = contains(["s3", "mediastore", "lambda", "mediapackagev2"], var.origin_access_control_origin_type)
    error_message = "origin_access_control_origin_type must be one of s3, mediastore, lambda or mediapackagev2."
  }
}

variable "origin_access_control_signing_behavior" {
  description = "Signing behavior of the created origin access control. Valid values: always, never, no-override."
  type        = string
  default     = "always"

  validation {
    condition     = contains(["always", "never", "no-override"], var.origin_access_control_signing_behavior)
    error_message = "origin_access_control_signing_behavior must be one of always, never or no-override."
  }
}

variable "create_cache_policy" {
  description = "Whether to create a managed-style cache policy owned by this module."
  type        = bool
  default     = false
}

variable "cache_policy" {
  description = "Settings for the cache policy created when create_cache_policy is true."
  type = object({
    min_ttl                       = optional(number, 0)
    default_ttl                   = optional(number, 86400)
    max_ttl                       = optional(number, 31536000)
    enable_accept_encoding_brotli = optional(bool, true)
    enable_accept_encoding_gzip   = optional(bool, true)
    cookie_behavior               = optional(string, "none")
    cookies                       = optional(list(string), [])
    header_behavior               = optional(string, "none")
    headers                       = optional(list(string), [])
    query_string_behavior         = optional(string, "none")
    query_strings                 = optional(list(string), [])
  })
  default = {}
}

variable "create_response_headers_policy" {
  description = "Whether to create a response headers policy applying strict security headers."
  type        = bool
  default     = false
}

variable "response_headers_policy" {
  description = "Settings for the response headers policy created when create_response_headers_policy is true."
  type = object({
    frame_option            = optional(string, "DENY")
    referrer_policy         = optional(string, "strict-origin-when-cross-origin")
    hsts_max_age_sec        = optional(number, 63072000)
    hsts_include_subdomains = optional(bool, true)
    hsts_preload            = optional(bool, true)
    content_security_policy = optional(string)
    custom_headers = optional(list(object({
      header   = string
      value    = string
      override = optional(bool, true)
    })), [])
  })
  default = {}
}

variable "tags" {
  description = "Tags applied to every resource created by this module."
  type        = map(string)
  default     = {}
}
