# -----------------------------------------------------------------------------
# Security resources
# -----------------------------------------------------------------------------

module "iam_roles" {
  for_each = var.iam_roles
  source   = "./modules/security/iam-role"

  name                       = try(each.value.name, "${var.project_name}-${each.key}")
  trusted_service_principals = try(each.value.trusted_service_principals, [])
  tags                       = local.common_tags
}

module "iam_policies" {
  for_each = var.iam_policies
  source   = "./modules/security/iam-policy"

  name = try(each.value.name, "${var.project_name}-${each.key}")
  tags = local.common_tags
}

module "kms_keys" {
  for_each = var.kms_keys
  source   = "./modules/security/kms"

  name = try(each.value.name, "${var.project_name}-${each.key}")
  tags = local.common_tags
}

module "acm_certificates" {
  for_each = var.acm_certificates
  source   = "./modules/security/acm-certificate"

  name = try(each.value.name, "${var.project_name}-${each.key}")
  tags = local.common_tags
}

module "secrets" {
  for_each = var.secrets
  source   = "./modules/security/secrets-manager"

  name = try(each.value.name, "${var.project_name}-${each.key}")
  tags = local.common_tags
}
