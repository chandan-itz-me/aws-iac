# -----------------------------------------------------------------------------
# Elastic File System
# -----------------------------------------------------------------------------

module "efs_filesystems" {
  for_each = var.efs_filesystems
  source   = "./modules/storage/efs"

  name = try(each.value.name, "${var.project_name}-${each.key}")
  tags = local.common_tags
}
