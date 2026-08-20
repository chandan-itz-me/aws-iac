resource "aws_vpc_peering_connection" "this" {
  vpc_id        = var.vpc_id
  peer_vpc_id   = var.peer_vpc_id
  peer_owner_id = var.peer_owner_id
  peer_region   = var.peer_region
  auto_accept   = var.auto_accept

  tags = merge(var.tags, { Name = var.name })
}

resource "aws_vpc_peering_connection_accepter" "this" {
  count = var.create_accepter ? 1 : 0

  vpc_peering_connection_id = aws_vpc_peering_connection.this.id
  auto_accept               = var.accepter_auto_accept

  tags = merge(var.tags, { Name = "${var.name}-accepter" })
}

resource "aws_vpc_peering_connection_options" "this" {
  count = var.requester_options != null || var.accepter_options != null ? 1 : 0

  vpc_peering_connection_id = var.create_accepter ? aws_vpc_peering_connection_accepter.this[0].id : aws_vpc_peering_connection.this.id

  dynamic "requester" {
    for_each = var.requester_options == null ? [] : [var.requester_options]

    content {
      allow_remote_vpc_dns_resolution = requester.value.allow_remote_vpc_dns_resolution
    }
  }

  dynamic "accepter" {
    for_each = var.accepter_options == null ? [] : [var.accepter_options]

    content {
      allow_remote_vpc_dns_resolution = accepter.value.allow_remote_vpc_dns_resolution
    }
  }
}

resource "aws_route" "this" {
  for_each = var.routes

  route_table_id              = each.value.route_table_id
  destination_cidr_block      = each.value.destination_cidr_block
  destination_ipv6_cidr_block = each.value.destination_ipv6_cidr_block
  vpc_peering_connection_id   = aws_vpc_peering_connection.this.id
}
