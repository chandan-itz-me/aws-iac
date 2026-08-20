variable "name" {
  description = "Name prefix applied to the API and all associated resources."
  type        = string
}

variable "description" {
  description = "Description of the API."
  type        = string
  default     = null
}

variable "protocol" {
  description = "API flavour to create. Valid values: HTTP and WEBSOCKET (API Gateway v2), REST (API Gateway v1)."
  type        = string
  default     = "HTTP"

  validation {
    condition     = contains(["HTTP", "WEBSOCKET", "REST"], var.protocol)
    error_message = "protocol must be one of HTTP, WEBSOCKET or REST."
  }
}

variable "disable_execute_api_endpoint" {
  description = "Whether to disable the default execute-api endpoint, forcing traffic through a custom domain."
  type        = bool
  default     = false
}

variable "route_selection_expression" {
  description = "Route selection expression. Required for WEBSOCKET APIs, for example $request.body.action."
  type        = string
  default     = null
}

variable "api_key_selection_expression" {
  description = "API key selection expression for WEBSOCKET APIs."
  type        = string
  default     = null
}

variable "cors_configuration" {
  description = "CORS configuration for HTTP APIs."
  type = object({
    allow_credentials = optional(bool, false)
    allow_headers     = optional(list(string))
    allow_methods     = optional(list(string))
    allow_origins     = optional(list(string))
    expose_headers    = optional(list(string))
    max_age           = optional(number)
  })
  default = null
}

variable "integrations" {
  description = "HTTP API integrations, keyed by a short logical name referenced from routes."
  type = map(object({
    integration_type              = string
    integration_uri               = optional(string)
    integration_method            = optional(string)
    integration_subtype           = optional(string)
    payload_format_version        = optional(string, "2.0")
    timeout_milliseconds          = optional(number)
    connection_type               = optional(string, "INTERNET")
    connection_id                 = optional(string)
    use_module_vpc_link           = optional(bool, false)
    request_parameters            = optional(map(string))
    request_templates             = optional(map(string))
    template_selection_expression = optional(string)
    passthrough_behavior          = optional(string)
    description                   = optional(string)
  }))
  default = {}
}

variable "routes" {
  description = "HTTP API routes keyed by route key, for example \"GET /orders\" or \"$default\"."
  type = map(object({
    integration_key      = optional(string)
    authorizer_key       = optional(string)
    authorizer_id        = optional(string)
    authorization_type   = optional(string, "NONE")
    authorization_scopes = optional(list(string))
    api_key_required     = optional(bool)
    operation_name       = optional(string)
  }))
  default = {}
}

variable "authorizers" {
  description = "HTTP API authorizers keyed by authorizer name. Use JWT for OIDC providers and REQUEST for Lambda authorizers."
  type = map(object({
    authorizer_type                   = string
    identity_sources                  = optional(list(string))
    authorizer_uri                    = optional(string)
    authorizer_payload_format_version = optional(string)
    authorizer_result_ttl_in_seconds  = optional(number)
    authorizer_credentials_arn        = optional(string)
    enable_simple_responses           = optional(bool)
    jwt_configuration = optional(object({
      audience = list(string)
      issuer   = string
    }))
  }))
  default = {}
}

variable "create_vpc_link" {
  description = "Whether to create a VPC link for private integrations."
  type        = bool
  default     = false
}

variable "vpc_link_subnet_ids" {
  description = "Subnets used by the VPC link. Required when create_vpc_link is true."
  type        = list(string)
  default     = []
}

variable "vpc_link_security_group_ids" {
  description = "Security groups used by the VPC link. Required when create_vpc_link is true."
  type        = list(string)
  default     = []
}

variable "stage_name" {
  description = "Name of the deployed stage."
  type        = string
  default     = "$default"
}

variable "stage_description" {
  description = "Description of the deployed stage."
  type        = string
  default     = null
}

variable "stage_variables" {
  description = "Stage variables exposed to integrations."
  type        = map(string)
  default     = null
}

variable "auto_deploy" {
  description = "Whether HTTP API changes are automatically deployed to the stage."
  type        = bool
  default     = true
}

variable "detailed_metrics_enabled" {
  description = "Whether detailed CloudWatch metrics are enabled for the stage."
  type        = bool
  default     = true
}

variable "throttling_burst_limit" {
  description = "Default route throttling burst limit."
  type        = number
  default     = null
}

variable "throttling_rate_limit" {
  description = "Default route throttling steady-state rate limit."
  type        = number
  default     = null
}

variable "logging_level" {
  description = "Execution logging level. Applies to REST APIs and WEBSOCKET APIs only. Valid values: OFF, ERROR, INFO."
  type        = string
  default     = "ERROR"

  validation {
    condition     = contains(["OFF", "ERROR", "INFO"], var.logging_level)
    error_message = "logging_level must be one of OFF, ERROR or INFO."
  }
}

variable "data_trace_enabled" {
  description = "Whether full request and response logging is enabled. Should stay false outside of debugging."
  type        = bool
  default     = false
}

variable "create_log_group" {
  description = "Whether to create a CloudWatch log group for access logs."
  type        = bool
  default     = true
}

variable "log_group_name" {
  description = "Name of the created log group. Defaults to /aws/apigateway/<name>."
  type        = string
  default     = null
}

variable "log_retention_in_days" {
  description = "Retention of the created access log group in days."
  type        = number
  default     = 90
}

variable "log_group_kms_key_arn" {
  description = "KMS key ARN used to encrypt the created access log group."
  type        = string
  default     = null
}

variable "access_log_destination_arn" {
  description = "ARN of an existing CloudWatch log group for access logs. Used when create_log_group is false."
  type        = string
  default     = null
}

variable "access_log_format" {
  description = "Access log format string written to the log group."
  type        = string
  default     = "{\"requestId\":\"$context.requestId\",\"ip\":\"$context.identity.sourceIp\",\"requestTime\":\"$context.requestTime\",\"httpMethod\":\"$context.httpMethod\",\"routeKey\":\"$context.routeKey\",\"status\":\"$context.status\",\"protocol\":\"$context.protocol\",\"responseLength\":\"$context.responseLength\",\"integrationErrorMessage\":\"$context.integrationErrorMessage\"}"
}

variable "create_domain_name" {
  description = "Whether to create a custom domain name and map it to the stage."
  type        = bool
  default     = false
}

variable "domain_name" {
  description = "Custom domain name for the API. Required when create_domain_name is true."
  type        = string
  default     = null
}

variable "domain_certificate_arn" {
  description = "ACM certificate ARN for the custom domain, in the same region as the API."
  type        = string
  default     = null
}

variable "api_mapping_key" {
  description = "Base path mapped under the custom domain. Null maps the domain root."
  type        = string
  default     = null
}

variable "lambda_permissions" {
  description = "Lambda invoke permissions granted to this API, keyed by an arbitrary logical name."
  type = map(object({
    function_name = string
    qualifier     = optional(string)
    statement_id  = optional(string)
    source_arn    = optional(string)
  }))
  default = {}
}

variable "openapi_body" {
  description = "OpenAPI definition rendered as a JSON string. Required when protocol is REST."
  type        = string
  default     = null
}

variable "put_rest_api_mode" {
  description = "How the OpenAPI body is applied to the REST API. Valid values: merge, overwrite."
  type        = string
  default     = "overwrite"

  validation {
    condition     = contains(["merge", "overwrite"], var.put_rest_api_mode)
    error_message = "put_rest_api_mode must be either 'merge' or 'overwrite'."
  }
}

variable "api_key_source" {
  description = "Source of the API key for REST API requests. Valid values: HEADER, AUTHORIZER."
  type        = string
  default     = "HEADER"

  validation {
    condition     = contains(["HEADER", "AUTHORIZER"], var.api_key_source)
    error_message = "api_key_source must be either 'HEADER' or 'AUTHORIZER'."
  }
}

variable "minimum_compression_size" {
  description = "Minimum response size in bytes before compression is applied on a REST API."
  type        = number
  default     = null
}

variable "rest_endpoint_types" {
  description = "Endpoint types of the REST API. Valid values: EDGE, REGIONAL, PRIVATE."
  type        = list(string)
  default     = ["REGIONAL"]
}

variable "rest_vpc_endpoint_ids" {
  description = "VPC endpoint IDs associated with a PRIVATE REST API."
  type        = list(string)
  default     = null
}

variable "xray_tracing_enabled" {
  description = "Whether AWS X-Ray tracing is enabled on the REST API stage."
  type        = bool
  default     = true
}

variable "cache_cluster_enabled" {
  description = "Whether a cache cluster is enabled on the REST API stage."
  type        = bool
  default     = false
}

variable "cache_cluster_size" {
  description = "Size of the REST API stage cache cluster in GB."
  type        = string
  default     = "0.5"
}

variable "tags" {
  description = "Tags applied to every resource created by this module."
  type        = map(string)
  default     = {}
}
