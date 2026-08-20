# -----------------------------------------------------------------------------
# Subnets and route tables
# -----------------------------------------------------------------------------

module "subnets" {
  source = "./modules/networking/subnets"

  name             = "${var.project_name}-${var.environment}"
  vpc_id           = module.vpc.vpc_id
  public_subnets   = var.public_subnets
  private_subnets  = var.private_subnets
  database_subnets = var.database_subnets
  nat_gateway_ids  = var.nat_gateway_ids

  internet_gateway_id             = module.vpc.internet_gateway_id
  create_database_subnet_group    = length(var.database_subnets) > 0
  create_elasticache_subnet_group = length(var.private_subnets) > 0
  tags                            = local.common_tags
}
