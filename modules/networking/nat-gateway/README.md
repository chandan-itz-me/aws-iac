# networking/nat-gateway

Creates NAT gateways from a map of public subnet IDs, either one per subnet for
zonal resilience or a single shared gateway for cost-sensitive environments. Elastic IPs
are allocated automatically unless existing allocation IDs are supplied, and private
connectivity is supported for NAT gateways that only need to reach other VPCs.
The `nat_gateway_ids_by_az` output feeds the `nat_gateway_ids` input of the subnets module directly.

## Usage

```hcl
module "nat_gateway" {
  source = "git::https://github.com/chandan-itz-me/aws-iac.git//modules/networking/nat-gateway?ref=v1.0.0"

  name = "prod-core"

  public_subnet_ids = {
    "eu-west-1a" = module.public_subnets.public_subnets["eu-west-1a"]
    "eu-west-1b" = module.public_subnets.public_subnets["eu-west-1b"]
  }

  single_nat_gateway = false

  tags = {
    Environment = "prod"
    ManagedBy   = "terraform"
  }
}
```

## Purpose

Creates Elastic IPs, public NAT gateways, and route-table routes for private subnet
egress as configured. It does not create the VPC, subnets, or internet gateway.

## Prerequisites and permissions

Provide a VPC with public subnets and an internet gateway, plus private route tables.
The deployer needs EC2 NAT, EIP, route, and tagging permissions. NAT gateways are
regional/AZ resources with meaningful hourly and data-processing cost.

## Implementation steps and configuration

Choose one-per-AZ or shared NAT topology, public subnet IDs, private route-table IDs,
connectivity type, and optional EIP allocation IDs. Prefer one NAT per production AZ
for failure isolation; use a shared NAT only with an accepted blast radius and cost plan.

## Composition and outputs

Pass `module.vpc.vpc_id`, public subnet IDs, and private route-table IDs from subnets.
Use NAT IDs, EIP addresses, and route IDs for diagnostics and firewall allowlists.

## Operations

Plan/apply and verify default routes from private subnets. Remove dependent routes before
destroy. Pin releases and review replacement/cost changes. Troubleshoot missing IGW,
private route tables, EIP quota, AZ mismatch, and asymmetric routing.

Validate egress from every private subnet and monitor NAT bytes, connections, and cost.
This module does not provide egress filtering or inspection.

`terraform-docs` generates the variable/output tables in CI.
<!-- BEGIN_TF_DOCS -->
<!-- END_TF_DOCS -->
