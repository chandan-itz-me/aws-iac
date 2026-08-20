# -----------------------------------------------------------------------------
# Central application log groups
# -----------------------------------------------------------------------------

module "application_logs" {
  source = "./modules/observability/cloudwatch-logs"

  name = "${var.project_name}-${var.environment}"
  log_groups = {
    application = {
      name              = "/${var.project_name}/${var.environment}/application"
      retention_in_days = 30
    }
  }
  tags = local.common_tags
}
