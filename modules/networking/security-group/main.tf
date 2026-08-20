locals {
  security_group_id  = var.create_before_destroy ? aws_security_group.cbd[0].id : aws_security_group.this[0].id
  security_group_arn = var.create_before_destroy ? aws_security_group.cbd[0].arn : aws_security_group.this[0].arn

  normalized_egress_rules = {
    for k, r in var.egress_rules : k => {
      description                  = r.description
      from_port                    = r.from_port
      to_port                      = r.to_port
      ip_protocol                  = r.ip_protocol
      cidr_ipv4                    = r.cidr_ipv4
      cidr_ipv6                    = r.cidr_ipv6
      prefix_list_id               = r.prefix_list_id
      referenced_security_group_id = r.referenced_security_group_id
      tags                         = r.tags
    }
  }

  default_egress_rules = var.default_egress_all ? {
    allow_all_ipv4 = {
      description                  = "Allow all outbound IPv4 traffic"
      from_port                    = null
      to_port                      = null
      ip_protocol                  = "-1"
      cidr_ipv4                    = "0.0.0.0/0"
      cidr_ipv6                    = null
      prefix_list_id               = null
      referenced_security_group_id = null
      tags                         = {}
    }
  } : {}

  egress_rules = merge(local.normalized_egress_rules, local.default_egress_rules)
}

resource "aws_security_group" "this" {
  count = var.create_before_destroy ? 0 : 1

  name                   = var.use_name_prefix ? null : var.name
  name_prefix            = var.use_name_prefix ? "${var.name}-" : null
  description            = var.description
  vpc_id                 = var.vpc_id
  revoke_rules_on_delete = var.revoke_rules_on_delete

  tags = merge(var.tags, { Name = var.name })
}

resource "aws_security_group" "cbd" {
  count = var.create_before_destroy ? 1 : 0

  name                   = var.use_name_prefix ? null : var.name
  name_prefix            = var.use_name_prefix ? "${var.name}-" : null
  description            = var.description
  vpc_id                 = var.vpc_id
  revoke_rules_on_delete = var.revoke_rules_on_delete

  tags = merge(var.tags, { Name = var.name })

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_vpc_security_group_ingress_rule" "this" {
  for_each = var.ingress_rules

  security_group_id            = local.security_group_id
  description                  = each.value.description
  from_port                    = each.value.from_port
  to_port                      = each.value.to_port
  ip_protocol                  = each.value.ip_protocol
  cidr_ipv4                    = each.value.cidr_ipv4
  cidr_ipv6                    = each.value.cidr_ipv6
  prefix_list_id               = each.value.prefix_list_id
  referenced_security_group_id = each.value.referenced_security_group_id

  tags = merge(var.tags, each.value.tags, { Name = "${var.name}-ingress-${each.key}" })
}

resource "aws_vpc_security_group_egress_rule" "this" {
  for_each = local.egress_rules

  security_group_id            = local.security_group_id
  description                  = each.value.description
  from_port                    = each.value.from_port
  to_port                      = each.value.to_port
  ip_protocol                  = each.value.ip_protocol
  cidr_ipv4                    = each.value.cidr_ipv4
  cidr_ipv6                    = each.value.cidr_ipv6
  prefix_list_id               = each.value.prefix_list_id
  referenced_security_group_id = each.value.referenced_security_group_id

  tags = merge(var.tags, each.value.tags, { Name = "${var.name}-egress-${each.key}" })
}
