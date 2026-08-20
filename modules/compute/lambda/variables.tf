variable "name" {
  description = "Function name and name prefix for the role, log group and related resources."
  type        = string
}

variable "description" {
  description = "Description of the Lambda function."
  type        = string
  default     = null
}

variable "package_type" {
  description = "Deployment package type. Valid values: Zip, Image."
  type        = string
  default     = "Zip"

  validation {
    condition     = contains(["Zip", "Image"], var.package_type)
    error_message = "package_type must be 'Zip' or 'Image'."
  }
}

variable "filename" {
  description = "Path to a local deployment package. Use with source_code_hash."
  type        = string
  default     = null
}

variable "source_code_hash" {
  description = "Base64 encoded SHA256 of the local deployment package, used to detect code changes."
  type        = string
  default     = null
}

variable "s3_bucket" {
  description = "S3 bucket holding the deployment package."
  type        = string
  default     = null
}

variable "s3_key" {
  description = "S3 object key of the deployment package."
  type        = string
  default     = null
}

variable "s3_object_version" {
  description = "Object version of the S3 deployment package."
  type        = string
  default     = null
}

variable "image_uri" {
  description = "ECR image URI used when package_type is Image."
  type        = string
  default     = null
}

variable "image_config" {
  description = "Container image entry point overrides. Only used when package_type is Image."
  type = object({
    command           = optional(list(string))
    entry_point       = optional(list(string))
    working_directory = optional(string)
  })
  default = null
}

variable "runtime" {
  description = "Managed runtime identifier. Ignored for container image packages."
  type        = string
  default     = null
}

variable "handler" {
  description = "Function entry point. Ignored for container image packages."
  type        = string
  default     = null
}

variable "architectures" {
  description = "Instruction set architecture. Valid values: x86_64, arm64."
  type        = list(string)
  default     = ["arm64"]

  validation {
    condition     = alltrue([for a in var.architectures : contains(["x86_64", "arm64"], a)])
    error_message = "architectures entries must be 'x86_64' or 'arm64'."
  }
}

variable "memory_size" {
  description = "Memory in MB allocated to the function."
  type        = number
  default     = 512
}

variable "timeout" {
  description = "Maximum execution time in seconds."
  type        = number
  default     = 30
}

variable "ephemeral_storage_size" {
  description = "Size in MB of the function /tmp directory."
  type        = number
  default     = null
}

variable "publish" {
  description = "Whether to publish a new immutable version on every change. Required for aliases and provisioned concurrency."
  type        = bool
  default     = false
}

variable "layers" {
  description = "Layer version ARNs attached to the function."
  type        = list(string)
  default     = []
}

variable "kms_key_arn" {
  description = "KMS key ARN used to encrypt environment variables at rest."
  type        = string
  default     = null
}

variable "environment_variables" {
  description = "Environment variables passed to the function."
  type        = map(string)
  default     = {}
  sensitive   = true
}

variable "vpc_config" {
  description = "VPC attachment for the function. Setting this also attaches the VPC access managed policy to a module-created role."
  type = object({
    subnet_ids         = list(string)
    security_group_ids = list(string)
  })
  default = null
}

variable "dead_letter_target_arn" {
  description = "SQS queue or SNS topic ARN receiving failed asynchronous invocations."
  type        = string
  default     = null
}

variable "tracing_mode" {
  description = "X-Ray tracing mode. Valid values: Active, PassThrough, or null to disable."
  type        = string
  default     = "Active"

  validation {
    condition     = var.tracing_mode == null || contains(["Active", "PassThrough"], coalesce(var.tracing_mode, "Active"))
    error_message = "tracing_mode must be 'Active', 'PassThrough' or null."
  }
}

variable "reserved_concurrent_executions" {
  description = "Reserved concurrency for the function. Use -1 for unreserved."
  type        = number
  default     = -1
}

variable "provisioned_concurrent_executions" {
  description = "Provisioned concurrency applied to the alias, or to the published version when no alias is created."
  type        = number
  default     = null
}

variable "create_role" {
  description = "Whether the module creates the execution role. When false, role_arn must be supplied."
  type        = bool
  default     = true
}

variable "role_arn" {
  description = "ARN of an existing execution role. Required when create_role is false."
  type        = string
  default     = null
}

variable "role_permissions_boundary_arn" {
  description = "Permissions boundary applied to the created execution role."
  type        = string
  default     = null
}

variable "additional_policy_arns" {
  description = "Extra managed policy ARNs attached to the created execution role."
  type        = list(string)
  default     = []
}

variable "inline_policy_json" {
  description = "IAM policy JSON attached inline to the created execution role."
  type        = string
  default     = null
}

variable "create_log_group" {
  description = "Whether the module creates the CloudWatch log group so retention and encryption are explicit."
  type        = bool
  default     = true
}

variable "log_retention_in_days" {
  description = "Retention applied to the module-created log group."
  type        = number
  default     = 30
}

variable "log_kms_key_arn" {
  description = "KMS key ARN used to encrypt the module-created log group."
  type        = string
  default     = null
}

variable "create_alias" {
  description = "Whether to create an alias pointing at the published version."
  type        = bool
  default     = false
}

variable "alias_name" {
  description = "Name of the alias created when create_alias is true."
  type        = string
  default     = "live"
}

variable "alias_description" {
  description = "Description of the alias."
  type        = string
  default     = null
}

variable "alias_function_version" {
  description = "Function version the alias points at. Defaults to the version published by this apply."
  type        = string
  default     = null
}

variable "create_function_url" {
  description = "Whether to expose a Lambda function URL."
  type        = bool
  default     = false
}

variable "function_url_authorization_type" {
  description = "Authorization model for the function URL. Valid values: AWS_IAM, NONE."
  type        = string
  default     = "AWS_IAM"

  validation {
    condition     = contains(["AWS_IAM", "NONE"], var.function_url_authorization_type)
    error_message = "function_url_authorization_type must be 'AWS_IAM' or 'NONE'."
  }
}

variable "function_url_invoke_mode" {
  description = "Invoke mode for the function URL. Valid values: BUFFERED, RESPONSE_STREAM."
  type        = string
  default     = "BUFFERED"

  validation {
    condition     = contains(["BUFFERED", "RESPONSE_STREAM"], var.function_url_invoke_mode)
    error_message = "function_url_invoke_mode must be 'BUFFERED' or 'RESPONSE_STREAM'."
  }
}

variable "function_url_qualifier" {
  description = "Alias or version the function URL targets. Defaults to the unqualified function."
  type        = string
  default     = null
}

variable "function_url_cors" {
  description = "CORS configuration for the function URL."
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

variable "permissions" {
  description = "Resource-based policy statements keyed by statement ID, granting event sources permission to invoke the function."
  type = map(object({
    action                 = optional(string, "lambda:InvokeFunction")
    principal              = string
    source_arn             = optional(string)
    source_account         = optional(string)
    principal_org_id       = optional(string)
    event_source_token     = optional(string)
    qualifier              = optional(string)
    function_url_auth_type = optional(string)
  }))
  default = {}
}

variable "event_source_mappings" {
  description = "Event source mappings keyed by a logical name, for SQS queues, Kinesis streams or DynamoDB streams."
  type = map(object({
    event_source_arn                   = string
    enabled                            = optional(bool, true)
    batch_size                         = optional(number)
    maximum_batching_window_in_seconds = optional(number)
    starting_position                  = optional(string)
    starting_position_timestamp        = optional(string)
    parallelization_factor             = optional(number)
    maximum_record_age_in_seconds      = optional(number)
    maximum_retry_attempts             = optional(number)
    bisect_batch_on_function_error     = optional(bool)
    function_response_types            = optional(list(string))
    filter_patterns                    = optional(list(string), [])
    maximum_concurrency                = optional(number)
    on_failure_destination_arn         = optional(string)
  }))
  default = {}
}

variable "tags" {
  description = "Tags applied to every resource created by this module."
  type        = map(string)
  default     = {}
}
