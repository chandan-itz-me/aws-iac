# networking/vpc

Creates a VPC with optional secondary CIDRs, an internet gateway, default security
group lockdown and flow logs. Subnets, route tables and NAT gateways are deliberately
kept in separate modules so they can be composed per environment.

## Usage

```hcl
module "vpc" {
  source = "git::https://github.com/chandan-itz-me/aws-iac.git//modules/networking/vpc?ref=v1.0.0"

  name       = "prod-core"
  cidr_block = "10.0.0.0/16"

  enable_flow_logs          = true
  flow_logs_destination_arn = aws_cloudwatch_log_group.flow.arn
  flow_logs_iam_role_arn    = aws_iam_role.flow.arn

  tags = {
    Environment = "prod"
    ManagedBy   = "terraform"
  }
}
```

## Purpose

Creates an Amazon VPC and the internet gateway, DHCP options, default security controls,
and optional flow-log resources defined by the inputs. Subnets, NAT, endpoints, and
security groups are separate composable modules.

## Prerequisites and permissions

Choose a non-overlapping CIDR and region/AZ strategy. The deployer needs VPC, EC2,
CloudWatch Logs, IAM PassRole, and KMS permissions for enabled flow logs. Confirm the
CIDR will not conflict with peered networks, VPNs, or corporate routes.

## Implementation steps and configuration

Set `name`, `cidr_block`, DNS settings, tenancy, and flow-log destinations. Enable DNS
support/hostnames for most workloads, encrypt logs, and restrict flow-log delivery.
Apply this module before subnets and route tables. Changing the CIDR is not an in-place
operation and may require replacement.

## Composition and outputs

Pass `module.vpc.vpc_id` and CIDR outputs to subnets, security groups, NAT, endpoints,
and peering. Consumers use VPC ID, ARN, CIDR, default security group, and log outputs.

## Operations

Plan/apply a saved plan, verify routes and DNS, and destroy dependent resources first.
Pin release tags and test provider upgrades. Troubleshoot overlapping CIDRs, quota,
flow-log role/KMS policy, region support, and dependencies preventing deletion.

Validate DNS, flow-log delivery, and CIDR allocation in a sandbox. This module does not
create subnet routes, NAT, endpoints, or inspection services.

`terraform-docs` generates the variable/output tables in CI.
<!-- BEGIN_TF_DOCS -->
<!-- END_TF_DOCS -->
