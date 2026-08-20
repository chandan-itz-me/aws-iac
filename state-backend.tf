# -----------------------------------------------------------------------------
# Remote state bootstrap
# Use this module from a separate bootstrap state before configuring the backend.
# -----------------------------------------------------------------------------

module "state_backends" {
  for_each = var.state_backends
  source   = "./modules/state-backend/s3-dynamodb-backend"

  name = try(each.value.name, "${var.project_name}-${each.key}")
  tags = local.common_tags
}
