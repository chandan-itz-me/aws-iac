# networking/subnets

Creates public, private, database and intra subnet tiers from maps keyed by a stable
name, along with the route tables and associations for each tier. The private tier can
use one route table per availability zone or a single shared table, and default routes
are only added when an internet gateway or NAT gateway is supplied. Optional RDS and
ElastiCache subnet groups can be created from the resulting subnets.

## Usage

Public subnets are created first so the NAT gateways have somewhere to live, then the
private tiers consume the resulting NAT gateway IDs. Splitting the tiers across two
module instances keeps the dependency one-directional.

```hcl
module "public_subnets" {
  source = "git::https://github.com/chandan-itz-me/aws-iac.git//modules/networking/subnets?ref=v1.0.0"

  name                = "prod-core-public"
  vpc_id              = module.vpc.vpc_id
  internet_gateway_id = module.vpc.internet_gateway_id

  public_subnets = {
    "eu-west-1a" = { cidr_block = "10.0.0.0/24", availability_zone = "eu-west-1a" }
    "eu-west-1b" = { cidr_block = "10.0.1.0/24", availability_zone = "eu-west-1b" }
  }

  tags = local.tags
}

module "private_subnets" {
  source = "git::https://github.com/chandan-itz-me/aws-iac.git//modules/networking/subnets?ref=v1.0.0"

  name            = "prod-core-private"
  vpc_id          = module.vpc.vpc_id
  nat_gateway_ids = module.nat_gateway.nat_gateway_ids_by_az

  private_subnets = {
    "eu-west-1a" = { cidr_block = "10.0.16.0/20", availability_zone = "eu-west-1a" }
    "eu-west-1b" = { cidr_block = "10.0.32.0/20", availability_zone = "eu-west-1b" }
  }

  database_subnets = {
    "eu-west-1a" = { cidr_block = "10.0.48.0/24", availability_zone = "eu-west-1a" }
    "eu-west-1b" = { cidr_block = "10.0.49.0/24", availability_zone = "eu-west-1b" }
  }

  create_database_subnet_group = true

  tags = local.tags
}
```

## Purpose

Creates public, private, database, or custom subnets, route tables, associations, and
optional routes/NAT associations from the supplied subnet maps.

## Prerequisites and permissions

Create a VPC first and provide its ID, CIDR/AZ placement, and route targets where used.
The deployer needs EC2 VPC, route-table, and tagging permissions. Validate AZ names and
CIDR containment in the selected region.

## Implementation steps and configuration

Define each subnet map with non-overlapping CIDRs and explicit AZs, then configure
public/private/database route associations and optional IPv6/extra routes. Keep database
subnets private and spread production workloads across at least two AZs. Empty maps
create no subnets; this module does not create NAT gateways.

## Composition and outputs

Pass `module.vpc.vpc_id`; feed public/private/database subnet ID maps into NAT, ALB,
ECS, RDS, EKS, and VPC endpoint modules. Consumers use subnet IDs, route-table IDs,
AZ maps, and CIDR maps for placement and security rules.

## Operations

Plan/apply and inspect route changes before applying. Destroy dependent ENIs and gateways
first. Pin tags and test upgrades. Common failures are overlapping CIDRs, invalid AZs,
missing route targets, and routes that conflict with managed associations.

`terraform-docs` generates the variable/output tables in CI.
<!-- BEGIN_TF_DOCS -->
<!-- END_TF_DOCS -->
