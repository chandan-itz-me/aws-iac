locals {
  subnet_keys = sort(keys(var.public_subnet_ids))
  nat_keys    = var.single_nat_gateway ? slice(local.subnet_keys, 0, min(1, length(local.subnet_keys))) : local.subnet_keys

  eip_keys = var.connectivity_type == "public" ? [
    for k in local.nat_keys : k if lookup(var.allocation_ids, k, null) == null
  ] : []

  nat_gateway_id_for_key = {
    for k in local.subnet_keys :
    k => var.single_nat_gateway ? try(aws_nat_gateway.this[local.nat_keys[0]].id, null) : aws_nat_gateway.this[k].id
  }

  nat_gateway_ids_by_az = {
    for az, ids in {
      for k in local.subnet_keys : lookup(var.availability_zones, k, k) => local.nat_gateway_id_for_key[k]...
    } : az => ids[0]
  }
}

resource "aws_eip" "this" {
  for_each = toset(local.eip_keys)

  domain = "vpc"

  tags = merge(var.tags, { Name = "${var.name}-nat-${each.key}" })
}

resource "aws_nat_gateway" "this" {
  for_each = toset(local.nat_keys)

  subnet_id         = var.public_subnet_ids[each.key]
  connectivity_type = var.connectivity_type
  allocation_id     = var.connectivity_type == "public" ? lookup(var.allocation_ids, each.key, try(aws_eip.this[each.key].id, null)) : null
  private_ip        = var.connectivity_type == "private" ? lookup(var.private_ips, each.key, null) : null

  tags = merge(var.tags, { Name = "${var.name}-nat-${each.key}" })
}
