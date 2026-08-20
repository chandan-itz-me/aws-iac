data "aws_partition" "current" {}

locals {
  create_subnet_group           = var.create_db_subnet_group && length(var.subnet_ids) > 0
  db_subnet_group_name          = try(aws_db_subnet_group.this[0].name, var.db_subnet_group_name)
  db_parameter_group_name       = try(aws_db_parameter_group.this[0].name, var.parameter_group_name)
  db_cluster_parameter_group    = try(aws_rds_cluster_parameter_group.this[0].name, var.cluster_parameter_group_name)
  create_monitoring_role        = var.create_monitoring_role && var.monitoring_interval > 0
  monitoring_role_arn           = try(aws_iam_role.monitoring[0].arn, var.monitoring_role_arn)
  final_snapshot_identifier     = var.skip_final_snapshot ? null : coalesce(var.final_snapshot_identifier, "${var.name}-final")
  master_password               = var.manage_master_user_password ? null : var.master_password
  manage_master_user_password   = var.manage_master_user_password ? true : null
  master_user_secret_kms_key_id = var.manage_master_user_password ? var.master_user_secret_kms_key_id : null
}

resource "aws_db_subnet_group" "this" {
  count = local.create_subnet_group ? 1 : 0

  name_prefix = "${var.name}-"
  description = "Subnet group for ${var.name}"
  subnet_ids  = var.subnet_ids

  tags = merge(var.tags, { Name = "${var.name}-subnet-group" })

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_db_parameter_group" "this" {
  count = var.create_db_parameter_group ? 1 : 0

  name_prefix = "${var.name}-"
  description = "Parameter group for ${var.name}"
  family      = var.parameter_group_family

  dynamic "parameter" {
    for_each = var.parameters

    content {
      name         = parameter.key
      value        = parameter.value.value
      apply_method = parameter.value.apply_method
    }
  }

  tags = merge(var.tags, { Name = "${var.name}-parameters" })

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_rds_cluster_parameter_group" "this" {
  count = var.create_cluster && var.create_db_cluster_parameter_group ? 1 : 0

  name_prefix = "${var.name}-cluster-"
  description = "Cluster parameter group for ${var.name}"
  family      = var.cluster_parameter_group_family

  dynamic "parameter" {
    for_each = var.cluster_parameters

    content {
      name         = parameter.key
      value        = parameter.value.value
      apply_method = parameter.value.apply_method
    }
  }

  tags = merge(var.tags, { Name = "${var.name}-cluster-parameters" })

  lifecycle {
    create_before_destroy = true
  }
}

data "aws_iam_policy_document" "monitoring_assume_role" {
  count = local.create_monitoring_role ? 1 : 0

  statement {
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["monitoring.rds.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "monitoring" {
  count = local.create_monitoring_role ? 1 : 0

  name_prefix        = "${var.name}-rds-monitoring-"
  description        = "Enhanced monitoring role for ${var.name}"
  assume_role_policy = data.aws_iam_policy_document.monitoring_assume_role[0].json

  tags = merge(var.tags, { Name = "${var.name}-rds-monitoring" })
}

resource "aws_iam_role_policy_attachment" "monitoring" {
  count = local.create_monitoring_role ? 1 : 0

  role       = aws_iam_role.monitoring[0].name
  policy_arn = "arn:${data.aws_partition.current.partition}:iam::aws:policy/service-role/AmazonRDSEnhancedMonitoringRole"
}

resource "aws_db_instance" "this" {
  count = var.create_cluster ? 0 : 1

  identifier            = var.name
  engine                = var.engine
  engine_version        = var.engine_version
  instance_class        = var.instance_class
  allocated_storage     = var.allocated_storage
  max_allocated_storage = var.max_allocated_storage
  storage_type          = var.storage_type
  iops                  = var.iops
  storage_throughput    = var.storage_throughput
  storage_encrypted     = var.storage_encrypted
  kms_key_id            = var.storage_encrypted ? var.kms_key_id : null

  db_name                       = var.database_name
  username                      = var.master_username
  password                      = local.master_password
  manage_master_user_password   = local.manage_master_user_password
  master_user_secret_kms_key_id = local.master_user_secret_kms_key_id
  port                          = var.port

  multi_az               = var.multi_az
  availability_zone      = var.multi_az ? null : var.availability_zone
  db_subnet_group_name   = local.db_subnet_group_name
  vpc_security_group_ids = var.vpc_security_group_ids
  publicly_accessible    = var.publicly_accessible
  network_type           = var.network_type
  ca_cert_identifier     = var.ca_cert_identifier

  parameter_group_name = local.db_parameter_group_name
  option_group_name    = var.option_group_name

  backup_retention_period   = var.backup_retention_period
  backup_window             = var.backup_window
  maintenance_window        = var.maintenance_window
  copy_tags_to_snapshot     = var.copy_tags_to_snapshot
  deletion_protection       = var.deletion_protection
  skip_final_snapshot       = var.skip_final_snapshot
  final_snapshot_identifier = local.final_snapshot_identifier
  snapshot_identifier       = var.snapshot_identifier

  performance_insights_enabled          = var.performance_insights_enabled
  performance_insights_retention_period = var.performance_insights_enabled ? var.performance_insights_retention_period : null
  performance_insights_kms_key_id       = var.performance_insights_enabled ? var.performance_insights_kms_key_id : null

  enabled_cloudwatch_logs_exports = var.enabled_cloudwatch_logs_exports
  monitoring_interval             = var.monitoring_interval
  monitoring_role_arn             = var.monitoring_interval > 0 ? local.monitoring_role_arn : null

  auto_minor_version_upgrade          = var.auto_minor_version_upgrade
  allow_major_version_upgrade         = var.allow_major_version_upgrade
  apply_immediately                   = var.apply_immediately
  iam_database_authentication_enabled = var.iam_database_authentication_enabled

  tags = merge(var.tags, { Name = var.name })
}

resource "aws_rds_cluster" "this" {
  count = var.create_cluster ? 1 : 0

  cluster_identifier = var.name
  engine             = var.engine
  engine_version     = var.engine_version
  engine_mode        = var.engine_mode
  availability_zones = length(var.availability_zones) > 0 ? var.availability_zones : null

  database_name                 = var.database_name
  master_username               = var.master_username
  master_password               = local.master_password
  manage_master_user_password   = local.manage_master_user_password
  master_user_secret_kms_key_id = local.master_user_secret_kms_key_id
  port                          = var.port

  db_subnet_group_name            = local.db_subnet_group_name
  vpc_security_group_ids          = var.vpc_security_group_ids
  db_cluster_parameter_group_name = local.db_cluster_parameter_group
  network_type                    = var.network_type

  storage_encrypted = var.storage_encrypted
  kms_key_id        = var.storage_encrypted ? var.kms_key_id : null

  backup_retention_period      = var.backup_retention_period
  preferred_backup_window      = var.backup_window
  preferred_maintenance_window = var.maintenance_window
  copy_tags_to_snapshot        = var.copy_tags_to_snapshot
  deletion_protection          = var.deletion_protection
  skip_final_snapshot          = var.skip_final_snapshot
  final_snapshot_identifier    = local.final_snapshot_identifier
  snapshot_identifier          = var.snapshot_identifier
  backtrack_window             = var.backtrack_window

  enabled_cloudwatch_logs_exports     = var.enabled_cloudwatch_logs_exports
  iam_database_authentication_enabled = var.iam_database_authentication_enabled
  allow_major_version_upgrade         = var.allow_major_version_upgrade
  apply_immediately                   = var.apply_immediately

  dynamic "serverlessv2_scaling_configuration" {
    for_each = var.serverlessv2_scaling_configuration != null ? [var.serverlessv2_scaling_configuration] : []

    content {
      min_capacity = serverlessv2_scaling_configuration.value.min_capacity
      max_capacity = serverlessv2_scaling_configuration.value.max_capacity
    }
  }

  tags = merge(var.tags, { Name = var.name })
}

resource "aws_rds_cluster_instance" "this" {
  for_each = var.create_cluster ? var.cluster_instances : {}

  identifier         = "${var.name}-${each.key}"
  cluster_identifier = aws_rds_cluster.this[0].id
  engine             = var.engine
  engine_version     = var.engine_version
  instance_class     = each.value.instance_class != null ? each.value.instance_class : var.instance_class
  availability_zone  = each.value.availability_zone
  promotion_tier     = each.value.promotion_tier

  db_subnet_group_name    = local.db_subnet_group_name
  db_parameter_group_name = local.db_parameter_group_name
  publicly_accessible     = each.value.publicly_accessible
  ca_cert_identifier      = var.ca_cert_identifier

  performance_insights_enabled          = var.performance_insights_enabled
  performance_insights_retention_period = var.performance_insights_enabled ? var.performance_insights_retention_period : null
  performance_insights_kms_key_id       = var.performance_insights_enabled ? var.performance_insights_kms_key_id : null

  monitoring_interval        = var.monitoring_interval
  monitoring_role_arn        = var.monitoring_interval > 0 ? local.monitoring_role_arn : null
  auto_minor_version_upgrade = var.auto_minor_version_upgrade
  apply_immediately          = var.apply_immediately

  tags = merge(var.tags, { Name = "${var.name}-${each.key}" })
}
