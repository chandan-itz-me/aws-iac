locals {
  private_route_table_keys = length(var.private_subnets) == 0 ? [] : (
    var.private_dedicated_route_table_per_az
    ? distinct([for s in var.private_subnets : s.availability_zone])
    : ["shared"]
  )

  private_subnet_route_table_key = {
    for k, s in var.private_subnets :
    k => var.private_dedicated_route_table_per_az ? s.availability_zone : "shared"
  }

  # Falls back to the first NAT gateway when the tier shares a single route table.
  private_nat_gateway_id = {
    for k in local.private_route_table_keys :
    k => lookup(var.nat_gateway_ids, k, try(values(var.nat_gateway_ids)[0], null))
  }

  private_nat_routes = {
    for k, id in local.private_nat_gateway_id : k => id if id != null
  }

  database_nat_gateway_id = try(values(var.nat_gateway_ids)[0], null)

  elasticache_subnet_ids = {
    public   = [for k in sort(keys(var.public_subnets)) : aws_subnet.public[k].id]
    private  = [for k in sort(keys(var.private_subnets)) : aws_subnet.private[k].id]
    database = [for k in sort(keys(var.database_subnets)) : aws_subnet.database[k].id]
    intra    = [for k in sort(keys(var.intra_subnets)) : aws_subnet.intra[k].id]
  }

  elasticache_subnet_count = {
    public   = length(var.public_subnets)
    private  = length(var.private_subnets)
    database = length(var.database_subnets)
    intra    = length(var.intra_subnets)
  }
}

resource "aws_subnet" "public" {
  for_each = var.public_subnets

  vpc_id                          = var.vpc_id
  cidr_block                      = each.value.cidr_block
  availability_zone               = each.value.availability_zone
  ipv6_cidr_block                 = each.value.ipv6_cidr_block
  assign_ipv6_address_on_creation = each.value.ipv6_cidr_block == null ? null : each.value.assign_ipv6_address_on_creation
  map_public_ip_on_launch         = coalesce(each.value.map_public_ip_on_launch, var.map_public_ip_on_launch)

  tags = merge(var.tags, each.value.tags, { Name = "${var.name}-public-${each.key}" })
}

resource "aws_subnet" "private" {
  for_each = var.private_subnets

  vpc_id                          = var.vpc_id
  cidr_block                      = each.value.cidr_block
  availability_zone               = each.value.availability_zone
  ipv6_cidr_block                 = each.value.ipv6_cidr_block
  assign_ipv6_address_on_creation = each.value.ipv6_cidr_block == null ? null : each.value.assign_ipv6_address_on_creation
  map_public_ip_on_launch         = false

  tags = merge(var.tags, each.value.tags, { Name = "${var.name}-private-${each.key}" })
}

resource "aws_subnet" "database" {
  for_each = var.database_subnets

  vpc_id                          = var.vpc_id
  cidr_block                      = each.value.cidr_block
  availability_zone               = each.value.availability_zone
  ipv6_cidr_block                 = each.value.ipv6_cidr_block
  assign_ipv6_address_on_creation = each.value.ipv6_cidr_block == null ? null : each.value.assign_ipv6_address_on_creation
  map_public_ip_on_launch         = false

  tags = merge(var.tags, each.value.tags, { Name = "${var.name}-database-${each.key}" })
}

resource "aws_subnet" "intra" {
  for_each = var.intra_subnets

  vpc_id                          = var.vpc_id
  cidr_block                      = each.value.cidr_block
  availability_zone               = each.value.availability_zone
  ipv6_cidr_block                 = each.value.ipv6_cidr_block
  assign_ipv6_address_on_creation = each.value.ipv6_cidr_block == null ? null : each.value.assign_ipv6_address_on_creation
  map_public_ip_on_launch         = false

  tags = merge(var.tags, each.value.tags, { Name = "${var.name}-intra-${each.key}" })
}

resource "aws_route_table" "public" {
  count = length(var.public_subnets) > 0 ? 1 : 0

  vpc_id = var.vpc_id
  tags   = merge(var.tags, { Name = "${var.name}-public" })
}

resource "aws_route_table" "private" {
  for_each = toset(local.private_route_table_keys)

  vpc_id = var.vpc_id
  tags   = merge(var.tags, { Name = "${var.name}-private-${each.key}" })
}

resource "aws_route_table" "database" {
  count = length(var.database_subnets) > 0 ? 1 : 0

  vpc_id = var.vpc_id
  tags   = merge(var.tags, { Name = "${var.name}-database" })
}

resource "aws_route_table" "intra" {
  count = length(var.intra_subnets) > 0 ? 1 : 0

  vpc_id = var.vpc_id
  tags   = merge(var.tags, { Name = "${var.name}-intra" })
}

resource "aws_route" "public_internet_gateway" {
  count = length(var.public_subnets) > 0 && var.internet_gateway_id != null ? 1 : 0

  route_table_id         = aws_route_table.public[0].id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = var.internet_gateway_id
}

resource "aws_route" "public_internet_gateway_ipv6" {
  count = length(var.public_subnets) > 0 && var.internet_gateway_id != null && var.create_ipv6_default_routes ? 1 : 0

  route_table_id              = aws_route_table.public[0].id
  destination_ipv6_cidr_block = "::/0"
  gateway_id                  = var.internet_gateway_id
}

resource "aws_route" "private_nat_gateway" {
  for_each = local.private_nat_routes

  route_table_id         = aws_route_table.private[each.key].id
  destination_cidr_block = "0.0.0.0/0"
  nat_gateway_id         = each.value
}

resource "aws_route" "database_nat_gateway" {
  count = length(var.database_subnets) > 0 && var.database_route_to_nat && local.database_nat_gateway_id != null ? 1 : 0

  route_table_id         = aws_route_table.database[0].id
  destination_cidr_block = "0.0.0.0/0"
  nat_gateway_id         = local.database_nat_gateway_id
}

resource "aws_route_table_association" "public" {
  for_each = aws_subnet.public

  subnet_id      = each.value.id
  route_table_id = aws_route_table.public[0].id
}

resource "aws_route_table_association" "private" {
  for_each = aws_subnet.private

  subnet_id      = each.value.id
  route_table_id = aws_route_table.private[local.private_subnet_route_table_key[each.key]].id
}

resource "aws_route_table_association" "database" {
  for_each = aws_subnet.database

  subnet_id      = each.value.id
  route_table_id = aws_route_table.database[0].id
}

resource "aws_route_table_association" "intra" {
  for_each = aws_subnet.intra

  subnet_id      = each.value.id
  route_table_id = aws_route_table.intra[0].id
}

resource "aws_db_subnet_group" "this" {
  count = var.create_database_subnet_group && length(var.database_subnets) > 0 ? 1 : 0

  name        = lower(coalesce(var.database_subnet_group_name, "${var.name}-db"))
  description = "Database subnet group for ${var.name}."
  subnet_ids  = [for k in sort(keys(var.database_subnets)) : aws_subnet.database[k].id]

  tags = merge(var.tags, { Name = lower(coalesce(var.database_subnet_group_name, "${var.name}-db")) })
}

resource "aws_elasticache_subnet_group" "this" {
  count = var.create_elasticache_subnet_group && local.elasticache_subnet_count[var.elasticache_subnet_tier] > 0 ? 1 : 0

  name        = lower(coalesce(var.elasticache_subnet_group_name, "${var.name}-cache"))
  description = "ElastiCache subnet group for ${var.name}."
  subnet_ids  = local.elasticache_subnet_ids[var.elasticache_subnet_tier]

  tags = merge(var.tags, { Name = lower(coalesce(var.elasticache_subnet_group_name, "${var.name}-cache")) })
}
