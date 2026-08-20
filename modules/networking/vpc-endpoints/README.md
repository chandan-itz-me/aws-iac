# networking/vpc-endpoints

Creates gateway endpoints for S3 and DynamoDB and interface endpoints for any AWS
service, both keyed by service short name so the region is resolved automatically.
Subnets, security groups and the private DNS setting can be supplied once as module
defaults and overridden per endpoint, and each endpoint accepts its own policy document.

## Usage

```hcl
module "vpc_endpoints" {
  source = "git::https://github.com/chandan-itz-me/aws-iac.git//modules/networking/vpc-endpoints?ref=v1.0.0"

  name               = "prod-core"
  vpc_id             = module.vpc.vpc_id
  subnet_ids         = module.subnets.private_subnet_ids
  security_group_ids = [module.endpoint_security_group.security_group_id]
  route_table_ids    = values(module.subnets.private_route_table_ids)

  gateway_endpoints = {
    s3       = {}
    dynamodb = {}
  }

  interface_endpoints = {
    ssm             = {}
    ssmmessages     = {}
    ec2messages     = {}
    "ecr.api"       = { service = "ecr.api" }
    "ecr.dkr"       = { service = "ecr.dkr" }
    secretsmanager  = {}
  }

  tags = {
    Environment = "prod"
    ManagedBy   = "terraform"
  }
}
```

## Purpose

Creates interface and/or gateway VPC endpoints, endpoint security-group rules, and route
table associations from the configured service map.

## Prerequisites and permissions

Provide VPC, private subnet IDs, route-table IDs, and a security group strategy. The
deployer needs EC2 endpoint, route, security-group, and tagging permissions, plus KMS
permissions for encrypted services. Confirm the service name exists in the region.

## Implementation steps and configuration

Choose endpoint type, service names, private DNS, policies, subnets, and route tables.
Use narrow endpoint policies and allow HTTPS from workload security groups. Gateway
endpoints need route-table associations; interface endpoints need subnet/AZ coverage.
Empty endpoint maps create nothing.

## Composition, outputs, and operations

Feed VPC/subnet/route-table IDs from networking modules and endpoint SG IDs from the
security-group module. Use endpoint IDs, DNS entries, ENIs, and prefix lists in routes
and policies. Plan/apply, test private service access, and remove consumers before
destroy. Troubleshoot DNS, endpoint policy, service/AZ support, SG ingress, and route
association errors. Pin release tags for upgrades.

Validate private DNS and service calls from each workload subnet. Endpoint policies do
not replace normal IAM permissions or security-group rules.

`terraform-docs` generates the variable/output tables in CI.
<!-- BEGIN_TF_DOCS -->
<!-- END_TF_DOCS -->
