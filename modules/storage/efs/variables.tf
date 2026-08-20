variable "name" {
  description = "Name prefix applied to the file system and all associated resources."
  type        = string
}

variable "creation_token" {
  description = "Idempotency token used at file system creation. Defaults to var.name."
  type        = string
  default     = null
}

variable "encrypted" {
  description = "Whether the file system is encrypted at rest."
  type        = bool
  default     = true
}

variable "kms_key_arn" {
  description = "ARN of the KMS key used to encrypt the file system. Defaults to the AWS managed EFS key."
  type        = string
  default     = null
}

variable "performance_mode" {
  description = "File system performance mode. Valid values: generalPurpose, maxIO."
  type        = string
  default     = "generalPurpose"

  validation {
    condition     = contains(["generalPurpose", "maxIO"], var.performance_mode)
    error_message = "performance_mode must be either 'generalPurpose' or 'maxIO'."
  }
}

variable "throughput_mode" {
  description = "File system throughput mode. Valid values: bursting, provisioned, elastic."
  type        = string
  default     = "elastic"

  validation {
    condition     = contains(["bursting", "provisioned", "elastic"], var.throughput_mode)
    error_message = "throughput_mode must be one of bursting, provisioned or elastic."
  }
}

variable "provisioned_throughput_in_mibps" {
  description = "Throughput in MiB/s provisioned for the file system. Only used when throughput_mode is provisioned."
  type        = number
  default     = null
}

variable "transition_to_ia" {
  description = "Lifecycle policy transition to Infrequent Access storage, e.g. AFTER_30_DAYS."
  type        = string
  default     = null
}

variable "transition_to_archive" {
  description = "Lifecycle policy transition to Archive storage, e.g. AFTER_90_DAYS."
  type        = string
  default     = null
}

variable "transition_to_primary_storage_class" {
  description = "Lifecycle policy transition back to primary storage, e.g. AFTER_1_ACCESS."
  type        = string
  default     = null
}

variable "replication_overwrite_protection" {
  description = "Protection against replication overwrite. Valid values: ENABLED, DISABLED."
  type        = string
  default     = "ENABLED"

  validation {
    condition     = contains(["ENABLED", "DISABLED"], var.replication_overwrite_protection)
    error_message = "replication_overwrite_protection must be either 'ENABLED' or 'DISABLED'."
  }
}

variable "vpc_id" {
  description = "ID of the VPC the module-created security group belongs to. Required when create_security_group is true."
  type        = string
  default     = null
}

variable "create_security_group" {
  description = "Whether to create a security group allowing NFS access to the mount targets."
  type        = bool
  default     = true
}

variable "allowed_cidr_blocks" {
  description = "CIDR blocks allowed to reach the mount targets on TCP 2049."
  type        = list(string)
  default     = []
}

variable "allowed_security_group_ids" {
  description = "Source security group IDs allowed to reach the mount targets on TCP 2049."
  type        = list(string)
  default     = []
}

variable "egress_cidr_blocks" {
  description = "CIDR blocks the module-created security group may send traffic to. Empty by default because EFS mount targets only respond to inbound NFS requests and never need to initiate outbound traffic."
  type        = list(string)
  default     = []
}

variable "security_group_ids" {
  description = "Additional existing security group IDs attached to every mount target."
  type        = list(string)
  default     = []
}

variable "mount_targets" {
  description = "Map of mount targets keyed by an arbitrary label, typically the availability zone."
  type = map(object({
    subnet_id  = string
    ip_address = optional(string)
  }))
  default = {}
}

variable "access_points" {
  description = "Map of EFS access points keyed by access point name."
  type = map(object({
    posix_user = optional(object({
      uid            = number
      gid            = number
      secondary_gids = optional(list(number))
    }))
    root_directory = optional(object({
      path = string
      creation_info = optional(object({
        owner_uid   = number
        owner_gid   = number
        permissions = string
      }))
    }))
    tags = optional(map(string), {})
  }))
  default = {}
}

variable "create_backup_policy" {
  description = "Whether to manage the AWS Backup policy for the file system."
  type        = bool
  default     = true
}

variable "backup_policy_status" {
  description = "State of the automatic backup policy. Valid values: ENABLED, DISABLED."
  type        = string
  default     = "ENABLED"

  validation {
    condition     = contains(["ENABLED", "DISABLED"], var.backup_policy_status)
    error_message = "backup_policy_status must be either 'ENABLED' or 'DISABLED'."
  }
}

variable "create_file_system_policy" {
  description = "Whether to attach a file system policy that denies non-TLS access."
  type        = bool
  default     = true
}

variable "file_system_policy_json" {
  description = "Additional file system policy JSON merged with the always-on DenyInsecureTransport statement."
  type        = string
  default     = null
}

variable "tags" {
  description = "Tags applied to every resource created by this module."
  type        = map(string)
  default     = {}
}
