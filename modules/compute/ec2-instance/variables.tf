variable "name" {
  description = "Name prefix applied to the instances and all associated resources."
  type        = string
}

variable "instance_count" {
  description = "Number of identical instances to create. Each instance is name-suffixed with its ordinal."
  type        = number
  default     = 1
}

variable "ami" {
  description = "AMI ID to launch. When null, ami_ssm_parameter must be supplied instead."
  type        = string
  default     = null
}

variable "ami_ssm_parameter" {
  description = "SSM parameter path resolved to an AMI ID when ami is not set, for example an AWS-published Amazon Linux alias path."
  type        = string
  default     = null
}

variable "instance_type" {
  description = "EC2 instance type to launch."
  type        = string
  default     = "t3.micro"
}

variable "subnet_ids" {
  description = "Subnet IDs to spread the instances across. Instances are assigned round-robin by ordinal."
  type        = list(string)
  default     = []
}

variable "vpc_security_group_ids" {
  description = "Security group IDs attached to the primary network interface."
  type        = list(string)
  default     = []
}

variable "key_name" {
  description = "Name of an existing EC2 key pair to associate with the instances."
  type        = string
  default     = null
}

variable "associate_public_ip_address" {
  description = "Whether to associate a public IPv4 address with the primary network interface."
  type        = bool
  default     = false
}

variable "private_ip" {
  description = "Static private IPv4 address to assign. Only usable when instance_count is 1."
  type        = string
  default     = null
}

variable "source_dest_check" {
  description = "Whether source/destination checking is enabled. Disable for NAT or routing appliances."
  type        = bool
  default     = true
}

variable "availability_zone" {
  description = "Availability zone to launch into. Normally left null so the subnet determines placement."
  type        = string
  default     = null
}

variable "placement_group" {
  description = "Name of an existing placement group to launch the instances into."
  type        = string
  default     = null
}

variable "tenancy" {
  description = "Tenancy of the instances. Valid values: default, dedicated, host."
  type        = string
  default     = "default"

  validation {
    condition     = contains(["default", "dedicated", "host"], var.tenancy)
    error_message = "tenancy must be one of default, dedicated or host."
  }
}

variable "monitoring" {
  description = "Whether detailed CloudWatch monitoring is enabled."
  type        = bool
  default     = false
}

variable "ebs_optimized" {
  description = "Whether the instances are EBS optimized."
  type        = bool
  default     = true
}

variable "disable_api_termination" {
  description = "Whether termination protection is enabled."
  type        = bool
  default     = false
}

variable "disable_api_stop" {
  description = "Whether stop protection is enabled."
  type        = bool
  default     = false
}

variable "hibernation" {
  description = "Whether the instances support hibernation. Requires an encrypted root volume."
  type        = bool
  default     = null
}

variable "cpu_credits" {
  description = "Credit option for burstable instance families. Valid values: standard, unlimited."
  type        = string
  default     = null

  validation {
    condition     = var.cpu_credits == null || contains(["standard", "unlimited"], coalesce(var.cpu_credits, "standard"))
    error_message = "cpu_credits must be 'standard' or 'unlimited'."
  }
}

variable "iam_instance_profile" {
  description = "Name of an existing IAM instance profile to attach. Ignored when create_iam_instance_profile is true."
  type        = string
  default     = null
}

variable "create_iam_instance_profile" {
  description = "Whether to create an instance profile from iam_role_name and attach it to the instances."
  type        = bool
  default     = false
}

variable "iam_role_name" {
  description = "Name of an existing IAM role wrapped by the created instance profile. Required when create_iam_instance_profile is true."
  type        = string
  default     = null
}

variable "user_data" {
  description = "Plain-text user data script rendered at launch. Mutually exclusive with user_data_base64."
  type        = string
  default     = null
}

variable "user_data_base64" {
  description = "Base64 encoded user data, for binary or gzipped payloads. Mutually exclusive with user_data."
  type        = string
  default     = null
}

variable "user_data_replace_on_change" {
  description = "Whether a change to user data forces instance replacement instead of an in-place update."
  type        = bool
  default     = false
}

variable "root_block_device" {
  description = "Root volume configuration. Encryption is enabled by default."
  type = object({
    volume_size           = optional(number, 30)
    volume_type           = optional(string, "gp3")
    iops                  = optional(number)
    throughput            = optional(number)
    encrypted             = optional(bool, true)
    kms_key_id            = optional(string)
    delete_on_termination = optional(bool, true)
    tags                  = optional(map(string), {})
  })
  default = {}
}

variable "ebs_block_devices" {
  description = "Additional EBS volumes managed inline by the instance, keyed by a logical name. Encryption is enabled by default."
  type = map(object({
    device_name           = string
    volume_size           = optional(number, 20)
    volume_type           = optional(string, "gp3")
    iops                  = optional(number)
    throughput            = optional(number)
    encrypted             = optional(bool, true)
    kms_key_id            = optional(string)
    snapshot_id           = optional(string)
    delete_on_termination = optional(bool, true)
    tags                  = optional(map(string), {})
  }))
  default = {}
}

variable "additional_ebs_volumes" {
  description = "Standalone EBS volumes created per instance and attached with a volume attachment, keyed by a logical name. Their lifecycle is independent of the instance."
  type = map(object({
    device_name                    = string
    size                           = optional(number, 20)
    type                           = optional(string, "gp3")
    iops                           = optional(number)
    throughput                     = optional(number)
    encrypted                      = optional(bool, true)
    kms_key_id                     = optional(string)
    snapshot_id                    = optional(string)
    stop_instance_before_detaching = optional(bool, false)
    tags                           = optional(map(string), {})
  }))
  default = {}
}

variable "metadata_options" {
  description = "Instance metadata service configuration. Defaults enforce IMDSv2 with a single hop."
  type = object({
    http_endpoint               = optional(string, "enabled")
    http_tokens                 = optional(string, "required")
    http_put_response_hop_limit = optional(number, 1)
    instance_metadata_tags      = optional(string, "disabled")
  })
  default = {}

  validation {
    condition     = contains(["required", "optional"], var.metadata_options.http_tokens)
    error_message = "metadata_options.http_tokens must be 'required' or 'optional'."
  }
}

variable "associate_elastic_ip" {
  description = "Whether to allocate and associate an Elastic IP with each instance."
  type        = bool
  default     = false
}

variable "volume_tags" {
  description = "Extra tags applied to all volumes attached at launch. Left empty to keep per-device tags authoritative."
  type        = map(string)
  default     = {}
}

variable "tags" {
  description = "Tags applied to every resource created by this module."
  type        = map(string)
  default     = {}
}
