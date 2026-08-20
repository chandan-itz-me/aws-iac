# -----------------------------------------------------------------------------
# Observability resources
# -----------------------------------------------------------------------------

module "cloudtrail_trails" {
  for_each = var.cloudtrail_trails
  source   = "./modules/observability/cloudtrail"

  name = try(each.value.name, "${var.project_name}-${each.key}")
  tags = local.common_tags
}

module "cloudwatch_alarms" {
  for_each = var.cloudwatch_alarms
  source   = "./modules/observability/cloudwatch-alarms"

  name = try(each.value.name, "${var.project_name}-${each.key}")
  tags = local.common_tags
}
