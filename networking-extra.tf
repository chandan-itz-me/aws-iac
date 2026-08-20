# -----------------------------------------------------------------------------
# Additional networking resources
# -----------------------------------------------------------------------------

module "route53_zones" {
  for_each = var.route53_zones
  source   = "./modules/networking/route53"

  name = try(each.value.name, each.key)
  tags = local.common_tags
}

module "security_groups" {
  for_each = var.security_groups
  source   = "./modules/networking/security-group"

  name   = try(each.value.name, "${var.project_name}-${each.key}")
  vpc_id = try(each.value.vpc_id, module.vpc.vpc_id)
  tags   = local.common_tags
}

module "vpc_endpoints" {
  for_each = var.vpc_endpoints
  source   = "./modules/networking/vpc-endpoints"

  name   = try(each.value.name, "${var.project_name}-${each.key}")
  vpc_id = try(each.value.vpc_id, module.vpc.vpc_id)
  tags   = local.common_tags
}

module "vpc_peerings" {
  for_each = var.vpc_peerings
  source   = "./modules/networking/vpc-peering"

  name        = try(each.value.name, "${var.project_name}-${each.key}")
  vpc_id      = try(each.value.vpc_id, module.vpc.vpc_id)
  peer_vpc_id = try(each.value.peer_vpc_id, null)
  tags        = local.common_tags
}
