# -----------------------------------------------------------------------------
# Database resources
# -----------------------------------------------------------------------------

module "dynamodb_tables" {
  for_each = var.dynamodb_tables
  source   = "./modules/database/dynamodb"

  name       = try(each.value.name, "${var.project_name}-${each.key}")
  hash_key   = try(each.value.hash_key, "id")
  attributes = try(each.value.attributes, [{ name = "id", type = "S" }])
  tags       = local.common_tags
}

module "rds_databases" {
  for_each = var.rds_databases
  source   = "./modules/database/rds"

  name   = try(each.value.name, "${var.project_name}-${each.key}")
  engine = try(each.value.engine, "postgres")
  tags   = local.common_tags
}

module "elasticache_clusters" {
  for_each = var.elasticache_clusters
  source   = "./modules/database/elasticache"

  name = try(each.value.name, "${var.project_name}-${each.key}")
  tags = local.common_tags
}
