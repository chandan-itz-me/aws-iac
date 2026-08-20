# networking/vpc-peering

Creates a VPC peering connection between two VPCs, in the same account and region or
across accounts and regions via `peer_owner_id` and `peer_region`. Optional DNS
resolution options and routes into the peer CIDR can be managed from the same module.
The accepter side is optional so the module stays usable from the requester account alone.

The module declares no provider blocks and no `configuration_aliases`, so every resource
uses the provider passed to the module. For cross-account or cross-region peering, keep
`create_accepter = false` here and instantiate a second copy of this module, or a bare
`aws_vpc_peering_connection_accepter`, with an aliased provider in the accepter account,
for example `providers = { aws = aws.peer }`.

## Usage

```hcl
module "vpc_peering" {
  source = "git::https://github.com/chandan-itz-me/aws-iac.git//modules/networking/vpc-peering?ref=v1.0.0"

  name        = "prod-to-shared"
  vpc_id      = module.vpc.vpc_id
  peer_vpc_id = var.shared_services_vpc_id

  auto_accept     = true
  create_accepter = false

  requester_options = {
    allow_remote_vpc_dns_resolution = true
  }

  routes = {
    private_a = {
      route_table_id         = module.subnets.private_route_table_ids["eu-west-1a"]
      destination_cidr_block = var.shared_services_cidr_block
    }
  }

  tags = {
    Environment = "prod"
    ManagedBy   = "terraform"
  }
}
```

## Purpose

Creates a VPC peering connection and optional accepter settings, DNS options, and route
entries for the requester and accepter route tables.

## Prerequisites and permissions

Provide both VPC IDs, owner/account/region details for cross-account or cross-region
peering, and route-table IDs. The deployer needs EC2 peering, route, and tagging
permissions in every participating account, with acceptance rights where required.

## Implementation steps and configuration

Confirm CIDRs do not overlap, create both VPCs and route tables, then configure peering
options and routes in both directions. Use explicit accepter approval for controlled
cross-account workflows. Peering is not transitive and does not replace a transit hub.

## Composition, outputs, and operations

Pass VPC and route-table outputs from the two networking states. Use connection ID,
status, accepter/requester VPC IDs, and route IDs for DNS/routing automation. Plan/apply
and verify both route directions; remove routes before destroy. Troubleshoot pending
acceptance, overlapping CIDRs, wrong region/account, route-table mismatch, and DNS
resolution settings. Pin tags and review provider upgrades.

Validate both directions with route and DNS tests. Peering is not transitive and does
not provide centralized inspection or automatic cross-account acceptance.

`terraform-docs` generates the variable/output tables in CI.
<!-- BEGIN_TF_DOCS -->
<!-- END_TF_DOCS -->
