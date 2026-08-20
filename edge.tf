# -----------------------------------------------------------------------------
# Edge and API resources
# -----------------------------------------------------------------------------

module "load_balancers" {
  for_each = var.load_balancers
  source   = "./modules/networking-edge/alb"

  name = try(each.value.name, "${var.project_name}-${each.key}")
  tags = local.common_tags
}

module "cloudfront_distributions" {
  for_each = var.cloudfront_distributions
  source   = "./modules/networking-edge/cloudfront"

  name                   = try(each.value.name, "${var.project_name}-${each.key}")
  origins                = try(each.value.origins, {})
  default_cache_behavior = try(each.value.default_cache_behavior, {})
  tags                   = local.common_tags
}

module "api_gateways" {
  for_each = var.api_gateways
  source   = "./modules/networking-edge/api-gateway"

  name = try(each.value.name, "${var.project_name}-${each.key}")
  tags = local.common_tags
}
