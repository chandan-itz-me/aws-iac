variable "name" {
  description = "Name prefix applied to the cache and all associated resources."
  type        = string
}

variable "description" {
  description = "Description of the replication group. Defaults to a generated string when null."
  type        = string
  default     = null
}

variable "engine" {
  description = "Cache engine. Valid values: redis, valkey, memcached. Memcached creates a cache cluster, the others create a replication group."
  type        = string
  default     = "valkey"

  validation {
    condition     = contains(["redis", "valkey", "memcached"], var.engine)
    error_message = "engine must be one of redis, valkey or memcached."
  }
}

variable "engine_version" {
  description = "Engine version to run. Leave null to let AWS select the current default version."
  type        = string
  default     = null
}

variable "node_type" {
  description = "Instance class used for the cache nodes, for example cache.t4g.medium."
  type        = string
  default     = "cache.t4g.micro"
}

variable "port" {
  description = "Port the cache listens on. Defaults to the engine default when null."
  type        = number
  default     = null
}

variable "num_cache_clusters" {
  description = "Number of nodes in a non-clustered replication group, including the primary. Ignored when num_node_groups is set."
  type        = number
  default     = 2
}

variable "num_node_groups" {
  description = "Number of shards for a cluster mode enabled replication group. Set to null for non-clustered mode."
  type        = number
  default     = null
}

variable "replicas_per_node_group" {
  description = "Number of read replicas per shard. Only used when num_node_groups is set."
  type        = number
  default     = 1
}

variable "automatic_failover_enabled" {
  description = "Whether the primary is automatically failed over to a replica on failure."
  type        = bool
  default     = true
}

variable "multi_az_enabled" {
  description = "Whether replicas are placed in a different availability zone from the primary."
  type        = bool
  default     = true
}

variable "data_tiering_enabled" {
  description = "Whether data tiering to SSD is enabled. Only supported on r6gd node types."
  type        = bool
  default     = false
}

variable "at_rest_encryption_enabled" {
  description = "Whether data is encrypted at rest."
  type        = bool
  default     = true
}

variable "kms_key_id" {
  description = "KMS key ARN used for encryption at rest. Defaults to the AWS managed key when null."
  type        = string
  default     = null
}

variable "transit_encryption_enabled" {
  description = "Whether in-transit encryption is enabled."
  type        = bool
  default     = true
}

variable "transit_encryption_mode" {
  description = "In-transit encryption mode used during migration. Valid values: preferred, required."
  type        = string
  default     = null

  validation {
    condition     = contains(["preferred", "required"], coalesce(var.transit_encryption_mode, "preferred"))
    error_message = "transit_encryption_mode must be 'preferred' or 'required'."
  }
}

variable "auth_token" {
  description = "Password used to access a transit-encrypted replication group. Requires transit_encryption_enabled."
  type        = string
  default     = null
  sensitive   = true
}

variable "num_cache_nodes" {
  description = "Number of nodes in the Memcached cluster."
  type        = number
  default     = 2
}

variable "az_mode" {
  description = "Availability zone placement for the Memcached cluster. Valid values: single-az, cross-az."
  type        = string
  default     = "cross-az"

  validation {
    condition     = contains(["single-az", "cross-az"], var.az_mode)
    error_message = "az_mode must be 'single-az' or 'cross-az'."
  }
}

variable "preferred_availability_zones" {
  description = "Availability zones for the Memcached nodes, in the same order as the nodes are created."
  type        = list(string)
  default     = []
}

variable "create_subnet_group" {
  description = "Whether to create a cache subnet group from subnet_ids."
  type        = bool
  default     = true
}

variable "subnet_ids" {
  description = "Subnet IDs used to build the cache subnet group. Required when create_subnet_group is true."
  type        = list(string)
  default     = []
}

variable "subnet_group_name" {
  description = "Name of an existing cache subnet group to use when one is not created by this module."
  type        = string
  default     = null
}

variable "security_group_ids" {
  description = "Security group IDs attached to the cache."
  type        = list(string)
  default     = []
}

variable "create_parameter_group" {
  description = "Whether to create a cache parameter group from parameters."
  type        = bool
  default     = false
}

variable "parameter_group_family" {
  description = "Family of the cache parameter group, for example valkey8 or memcached1.6. Required when create_parameter_group is true."
  type        = string
  default     = null
}

variable "parameters" {
  description = "Cache parameters keyed by parameter name, applied to the created parameter group."
  type        = map(string)
  default     = {}
}

variable "parameter_group_name" {
  description = "Name of an existing cache parameter group to use when one is not created by this module."
  type        = string
  default     = null
}

variable "maintenance_window" {
  description = "Weekly UTC time range for maintenance, for example sun:05:00-sun:06:00."
  type        = string
  default     = null
}

variable "snapshot_window" {
  description = "Daily UTC time range during which snapshots are taken, for example 03:00-04:00."
  type        = string
  default     = null
}

variable "snapshot_retention_limit" {
  description = "Number of days automatic snapshots are retained. Zero disables automatic snapshots."
  type        = number
  default     = 7
}

variable "final_snapshot_identifier" {
  description = "Name of the snapshot taken when the replication group is deleted."
  type        = string
  default     = null
}

variable "apply_immediately" {
  description = "Whether modifications are applied immediately rather than during the maintenance window."
  type        = bool
  default     = false
}

variable "auto_minor_version_upgrade" {
  description = "Whether minor engine upgrades are applied automatically during the maintenance window."
  type        = bool
  default     = true
}

variable "notification_topic_arn" {
  description = "ARN of an SNS topic that receives ElastiCache notifications."
  type        = string
  default     = null
}

variable "log_delivery_configuration" {
  description = "Log delivery configurations for slow and engine logs."
  type = list(object({
    destination      = string
    destination_type = string
    log_format       = optional(string, "json")
    log_type         = string
  }))
  default = []

  validation {
    condition = alltrue([
      for c in var.log_delivery_configuration :
      contains(["cloudwatch-logs", "kinesis-firehose"], c.destination_type)
    ])
    error_message = "destination_type must be 'cloudwatch-logs' or 'kinesis-firehose'."
  }

  validation {
    condition = alltrue([
      for c in var.log_delivery_configuration :
      contains(["slow-log", "engine-log"], c.log_type)
    ])
    error_message = "log_type must be 'slow-log' or 'engine-log'."
  }

  validation {
    condition = alltrue([
      for c in var.log_delivery_configuration :
      contains(["text", "json"], c.log_format)
    ])
    error_message = "log_format must be 'text' or 'json'."
  }
}

variable "tags" {
  description = "Tags applied to every resource created by this module."
  type        = map(string)
  default     = {}
}
