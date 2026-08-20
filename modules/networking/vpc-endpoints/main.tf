data "aws_vpc_endpoint_service" "gateway" {
  for_each = { for k, e in var.gateway_endpoints : k => coalesce(e.service, k) if e.service_name == null }

  service      = each.value
  service_type = "Gateway"
}

data "aws_vpc_endpoint_service" "interface" {
  for_each = { for k, e in var.interface_endpoints : k => coalesce(e.service, k) if e.service_name == null }

  service      = each.value
  service_type = "Interface"
}

locals {
  gateway_service_names = {
    for k, e in var.gateway_endpoints :
    k => e.service_name != null ? e.service_name : data.aws_vpc_endpoint_service.gateway[k].service_name
  }

  interface_service_names = {
    for k, e in var.interface_endpoints :
    k => e.service_name != null ? e.service_name : data.aws_vpc_endpoint_service.interface[k].service_name
  }
}

resource "aws_vpc_endpoint" "gateway" {
  for_each = var.gateway_endpoints

  vpc_id            = var.vpc_id
  service_name      = local.gateway_service_names[each.key]
  vpc_endpoint_type = "Gateway"
  route_table_ids   = length(each.value.route_table_ids) > 0 ? each.value.route_table_ids : var.route_table_ids
  policy            = each.value.policy

  tags = merge(var.tags, each.value.tags, { Name = "${var.name}-${each.key}" })
}

resource "aws_vpc_endpoint" "interface" {
  for_each = var.interface_endpoints

  vpc_id              = var.vpc_id
  service_name        = local.interface_service_names[each.key]
  vpc_endpoint_type   = "Interface"
  subnet_ids          = length(each.value.subnet_ids) > 0 ? each.value.subnet_ids : var.subnet_ids
  security_group_ids  = length(each.value.security_group_ids) > 0 ? each.value.security_group_ids : var.security_group_ids
  private_dns_enabled = coalesce(each.value.private_dns_enabled, var.private_dns_enabled)
  ip_address_type     = each.value.ip_address_type
  policy              = each.value.policy

  dynamic "dns_options" {
    for_each = each.value.dns_record_ip_type == null ? [] : [each.value.dns_record_ip_type]

    content {
      dns_record_ip_type = dns_options.value
    }
  }

  tags = merge(var.tags, each.value.tags, { Name = "${var.name}-${each.key}" })
}
