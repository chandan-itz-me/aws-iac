# -----------------------------------------------------------------------------
# Application artifact bucket
# -----------------------------------------------------------------------------

module "artifact_bucket" {
  source = "./modules/storage/s3-bucket"

  name          = "${var.project_name}-${var.environment}-artifacts"
  bucket        = var.artifact_bucket_name
  force_destroy = false
  tags          = local.common_tags
}
