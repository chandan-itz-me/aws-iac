variable "name" {
  description = "Name prefix applied to the database instance or cluster and all associated resources."
  type        = string
}

variable "create_cluster" {
  description = "Whether to create an Aurora cluster (true) or a single RDS instance (false)."
  type        = bool
  default     = false
}

variable "engine" {
  description = "Database engine. Examples: postgres, mysql, mariadb, aurora-postgresql, aurora-mysql."
  type        = string
}

variable "engine_version" {
  description = "Engine version to run. Leave null to let AWS select the current default version."
  type        = string
  default     = null
}

variable "engine_mode" {
  description = "Aurora engine mode. Valid values: provisioned, serverless. Only used when create_cluster is true."
  type        = string
  default     = "provisioned"

  validation {
    condition     = contains(["provisioned", "serverless"], var.engine_mode)
    error_message = "engine_mode must be 'provisioned' or 'serverless'."
  }
}

variable "instance_class" {
  description = "Instance class for the RDS instance, and the default class for Aurora cluster instances."
  type        = string
  default     = "db.t3.medium"
}

variable "allocated_storage" {
  description = "Allocated storage in GiB. Not used for Aurora clusters."
  type        = number
  default     = 20
}

variable "max_allocated_storage" {
  description = "Upper limit in GiB for storage autoscaling. Set to null to disable autoscaling."
  type        = number
  default     = null
}

variable "storage_type" {
  description = "Storage type for the instance. Valid values: gp2, gp3, io1, io2, standard."
  type        = string
  default     = "gp3"

  validation {
    condition     = contains(["gp2", "gp3", "io1", "io2", "standard"], var.storage_type)
    error_message = "storage_type must be one of gp2, gp3, io1, io2 or standard."
  }
}

variable "iops" {
  description = "Provisioned IOPS for the storage volume. Only valid for gp3, io1 and io2."
  type        = number
  default     = null
}

variable "storage_throughput" {
  description = "Provisioned storage throughput in MiB/s. Only valid for gp3."
  type        = number
  default     = null
}

variable "storage_encrypted" {
  description = "Whether storage is encrypted at rest."
  type        = bool
  default     = true
}

variable "kms_key_id" {
  description = "KMS key ARN used to encrypt storage. Defaults to the AWS managed RDS key when null."
  type        = string
  default     = null
}

variable "database_name" {
  description = "Name of the initial database created on the instance or cluster."
  type        = string
  default     = null
}

variable "master_username" {
  description = "Master user name for the database."
  type        = string
  default     = null
}

variable "master_password" {
  description = "Master user password. Only used when manage_master_user_password is false."
  type        = string
  default     = null
  sensitive   = true
}

variable "manage_master_user_password" {
  description = "Whether RDS manages the master user password in Secrets Manager instead of using master_password."
  type        = bool
  default     = true
}

variable "master_user_secret_kms_key_id" {
  description = "KMS key ID used to encrypt the RDS managed master user secret."
  type        = string
  default     = null
}

variable "port" {
  description = "Port the database listens on. Defaults to the engine default when null."
  type        = number
  default     = null
}

variable "multi_az" {
  description = "Whether to deploy the instance across multiple availability zones. Not used for Aurora clusters."
  type        = bool
  default     = true
}

variable "availability_zone" {
  description = "Availability zone for a single-AZ instance. Ignored when multi_az is true."
  type        = string
  default     = null
}

variable "availability_zones" {
  description = "Availability zones the Aurora cluster may place instances in."
  type        = list(string)
  default     = []
}

variable "create_db_subnet_group" {
  description = "Whether to create a DB subnet group from subnet_ids."
  type        = bool
  default     = true
}

variable "subnet_ids" {
  description = "Subnet IDs used to build the DB subnet group. Required when create_db_subnet_group is true."
  type        = list(string)
  default     = []
}

variable "db_subnet_group_name" {
  description = "Name of an existing DB subnet group to use when one is not created by this module."
  type        = string
  default     = null
}

variable "vpc_security_group_ids" {
  description = "Security group IDs attached to the database."
  type        = list(string)
  default     = []
}

variable "publicly_accessible" {
  description = "Whether the instance receives a public IP address."
  type        = bool
  default     = false
}

variable "network_type" {
  description = "Network type of the database. Valid values: IPV4, DUAL."
  type        = string
  default     = "IPV4"

  validation {
    condition     = contains(["IPV4", "DUAL"], var.network_type)
    error_message = "network_type must be 'IPV4' or 'DUAL'."
  }
}

variable "ca_cert_identifier" {
  description = "Identifier of the CA certificate bundle used for the database connection."
  type        = string
  default     = null
}

variable "create_db_parameter_group" {
  description = "Whether to create a DB parameter group from parameters."
  type        = bool
  default     = false
}

variable "parameter_group_family" {
  description = "Family of the DB parameter group, for example postgres16. Required when create_db_parameter_group is true."
  type        = string
  default     = null
}

variable "parameters" {
  description = "Database parameters keyed by parameter name, applied to the created DB parameter group."
  type = map(object({
    value        = string
    apply_method = optional(string, "immediate")
  }))
  default = {}
}

variable "parameter_group_name" {
  description = "Name of an existing DB parameter group to use when one is not created by this module."
  type        = string
  default     = null
}

variable "create_db_cluster_parameter_group" {
  description = "Whether to create an Aurora cluster parameter group from cluster_parameters."
  type        = bool
  default     = false
}

variable "cluster_parameter_group_family" {
  description = "Family of the cluster parameter group, for example aurora-postgresql16. Required when create_db_cluster_parameter_group is true."
  type        = string
  default     = null
}

variable "cluster_parameters" {
  description = "Aurora cluster parameters keyed by parameter name, applied to the created cluster parameter group."
  type = map(object({
    value        = string
    apply_method = optional(string, "immediate")
  }))
  default = {}
}

variable "cluster_parameter_group_name" {
  description = "Name of an existing cluster parameter group to use when one is not created by this module."
  type        = string
  default     = null
}

variable "option_group_name" {
  description = "Name of an existing option group to associate with the instance."
  type        = string
  default     = null
}

variable "cluster_instances" {
  description = "Aurora cluster instances keyed by suffix. Only used when create_cluster is true."
  type = map(object({
    instance_class      = optional(string)
    availability_zone   = optional(string)
    promotion_tier      = optional(number, 1)
    publicly_accessible = optional(bool, false)
  }))
  default = {}
}

variable "serverlessv2_scaling_configuration" {
  description = "Aurora Serverless v2 scaling limits in ACUs. Set to null for provisioned clusters."
  type = object({
    min_capacity = number
    max_capacity = number
  })
  default = null
}

variable "backup_retention_period" {
  description = "Number of days automated backups are retained."
  type        = number
  default     = 7

  validation {
    condition     = var.backup_retention_period >= 1 && var.backup_retention_period <= 35
    error_message = "backup_retention_period must be between 1 and 35 days."
  }
}

variable "backup_window" {
  description = "Daily UTC time range during which automated backups are taken, for example 03:00-04:00."
  type        = string
  default     = null
}

variable "maintenance_window" {
  description = "Weekly UTC time range for maintenance, for example sun:05:00-sun:06:00."
  type        = string
  default     = null
}

variable "copy_tags_to_snapshot" {
  description = "Whether to copy resource tags to snapshots."
  type        = bool
  default     = true
}

variable "deletion_protection" {
  description = "Whether deletion protection is enabled."
  type        = bool
  default     = true
}

variable "skip_final_snapshot" {
  description = "Whether to skip the final snapshot on destroy."
  type        = bool
  default     = false
}

variable "final_snapshot_identifier" {
  description = "Identifier of the final snapshot. Defaults to <name>-final when a final snapshot is taken."
  type        = string
  default     = null
}

variable "snapshot_identifier" {
  description = "Snapshot or cluster snapshot identifier to restore the database from."
  type        = string
  default     = null
}

variable "backtrack_window" {
  description = "Aurora MySQL backtrack window in seconds. Set to 0 to disable."
  type        = number
  default     = 0
}

variable "performance_insights_enabled" {
  description = "Whether Performance Insights is enabled."
  type        = bool
  default     = true
}

variable "performance_insights_retention_period" {
  description = "Performance Insights retention in days. Valid values: 7, 731, or a multiple of 31 up to 713."
  type        = number
  default     = 7
}

variable "performance_insights_kms_key_id" {
  description = "KMS key ARN used to encrypt Performance Insights data."
  type        = string
  default     = null
}

variable "enabled_cloudwatch_logs_exports" {
  description = "Log types exported to CloudWatch Logs, for example postgresql, audit, error, general, slowquery."
  type        = list(string)
  default     = []
}

variable "monitoring_interval" {
  description = "Enhanced monitoring interval in seconds. Valid values: 0, 1, 5, 10, 15, 30, 60. Zero disables it."
  type        = number
  default     = 60

  validation {
    condition     = contains([0, 1, 5, 10, 15, 30, 60], var.monitoring_interval)
    error_message = "monitoring_interval must be one of 0, 1, 5, 10, 15, 30 or 60."
  }
}

variable "create_monitoring_role" {
  description = "Whether to create the enhanced monitoring IAM role. Ignored when monitoring_interval is 0."
  type        = bool
  default     = true
}

variable "monitoring_role_arn" {
  description = "ARN of an existing enhanced monitoring role to use when one is not created by this module."
  type        = string
  default     = null
}

variable "auto_minor_version_upgrade" {
  description = "Whether minor engine upgrades are applied automatically during the maintenance window."
  type        = bool
  default     = true
}

variable "allow_major_version_upgrade" {
  description = "Whether major engine version upgrades are allowed."
  type        = bool
  default     = false
}

variable "apply_immediately" {
  description = "Whether modifications are applied immediately rather than during the maintenance window."
  type        = bool
  default     = false
}

variable "iam_database_authentication_enabled" {
  description = "Whether IAM database authentication is enabled."
  type        = bool
  default     = true
}

variable "tags" {
  description = "Tags applied to every resource created by this module."
  type        = map(string)
  default     = {}
}
