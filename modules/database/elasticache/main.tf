locals {
  is_memcached = var.engine == "memcached"

  create_subnet_group = var.create_subnet_group && length(var.subnet_ids) > 0
  subnet_group_name   = try(aws_elasticache_subnet_group.this[0].name, var.subnet_group_name)
  parameter_group     = try(aws_elasticache_parameter_group.this[0].name, var.parameter_group_name)

  cluster_mode_enabled = var.num_node_groups != null
  num_cache_clusters   = local.cluster_mode_enabled ? null : var.num_cache_clusters
}

resource "aws_elasticache_subnet_group" "this" {
  count = local.create_subnet_group ? 1 : 0

  name        = "${var.name}-subnet-group"
  description = "Subnet group for ${var.name}"
  subnet_ids  = var.subnet_ids

  tags = merge(var.tags, { Name = "${var.name}-subnet-group" })
}

resource "aws_elasticache_parameter_group" "this" {
  count = var.create_parameter_group ? 1 : 0

  name        = "${var.name}-parameters"
  description = "Parameter group for ${var.name}"
  family      = var.parameter_group_family

  dynamic "parameter" {
    for_each = var.parameters

    content {
      name  = parameter.key
      value = parameter.value
    }
  }

  tags = merge(var.tags, { Name = "${var.name}-parameters" })
}

# Scaling num_cache_clusters outside Terraform requires a lifecycle ignore_changes in the caller.
resource "aws_elasticache_replication_group" "this" {
  count = local.is_memcached ? 0 : 1

  replication_group_id = var.name
  description          = coalesce(var.description, "Managed by Terraform: ${var.name}")

  engine         = var.engine
  engine_version = var.engine_version
  node_type      = var.node_type
  port           = var.port

  num_cache_clusters      = local.num_cache_clusters
  num_node_groups         = var.num_node_groups
  replicas_per_node_group = local.cluster_mode_enabled ? var.replicas_per_node_group : null

  automatic_failover_enabled = var.automatic_failover_enabled
  multi_az_enabled           = var.multi_az_enabled
  data_tiering_enabled       = var.data_tiering_enabled

  at_rest_encryption_enabled = var.at_rest_encryption_enabled
  kms_key_id                 = var.at_rest_encryption_enabled ? var.kms_key_id : null
  transit_encryption_enabled = var.transit_encryption_enabled
  transit_encryption_mode    = var.transit_encryption_enabled ? var.transit_encryption_mode : null
  auth_token                 = var.transit_encryption_enabled ? var.auth_token : null

  subnet_group_name    = local.subnet_group_name
  security_group_ids   = var.security_group_ids
  parameter_group_name = local.parameter_group

  maintenance_window        = var.maintenance_window
  snapshot_window           = var.snapshot_window
  snapshot_retention_limit  = var.snapshot_retention_limit
  final_snapshot_identifier = var.final_snapshot_identifier

  apply_immediately          = var.apply_immediately
  auto_minor_version_upgrade = var.auto_minor_version_upgrade
  notification_topic_arn     = var.notification_topic_arn

  dynamic "log_delivery_configuration" {
    for_each = var.log_delivery_configuration

    content {
      destination      = log_delivery_configuration.value.destination
      destination_type = log_delivery_configuration.value.destination_type
      log_format       = log_delivery_configuration.value.log_format
      log_type         = log_delivery_configuration.value.log_type
    }
  }

  tags = merge(var.tags, { Name = var.name })
}

resource "aws_elasticache_cluster" "this" {
  count = local.is_memcached ? 1 : 0

  cluster_id     = var.name
  engine         = var.engine
  engine_version = var.engine_version
  node_type      = var.node_type
  port           = var.port

  num_cache_nodes              = var.num_cache_nodes
  az_mode                      = var.az_mode
  preferred_availability_zones = length(var.preferred_availability_zones) > 0 ? var.preferred_availability_zones : null

  subnet_group_name    = local.subnet_group_name
  security_group_ids   = var.security_group_ids
  parameter_group_name = local.parameter_group

  maintenance_window         = var.maintenance_window
  apply_immediately          = var.apply_immediately
  auto_minor_version_upgrade = var.auto_minor_version_upgrade
  notification_topic_arn     = var.notification_topic_arn

  dynamic "log_delivery_configuration" {
    for_each = var.log_delivery_configuration

    content {
      destination      = log_delivery_configuration.value.destination
      destination_type = log_delivery_configuration.value.destination_type
      log_format       = log_delivery_configuration.value.log_format
      log_type         = log_delivery_configuration.value.log_type
    }
  }

  tags = merge(var.tags, { Name = var.name })
}
