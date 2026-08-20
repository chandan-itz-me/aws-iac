# -----------------------------------------------------------------------------
# NAT gateways
# -----------------------------------------------------------------------------

module "nat_gateway" {
  source = "./modules/networking/nat-gateway"

  name              = "${var.project_name}-${var.environment}"
  public_subnet_ids = module.subnets.public_subnets
  tags              = local.common_tags
}
