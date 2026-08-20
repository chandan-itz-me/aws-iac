# database/elasticache

Provisions an ElastiCache cache in one of two shapes: a replication group for Redis or
Valkey (with optional cluster mode), or a cache cluster for Memcached, selected by the
`engine` variable. Subnet and parameter groups can be created by the module or supplied.
Encryption at rest and in transit are enabled by default.

Node counts changed by an external autoscaler should be excluded from drift by adding
`lifecycle { ignore_changes = [num_cache_clusters] }` in the calling configuration.

## Usage

```hcl
module "cache" {
  source = "git::https://github.com/chandan-itz-me/aws-iac.git//modules/database/elasticache?ref=v1.0.0"

  name           = "prod-sessions"
  engine         = "valkey"
  engine_version = "8.0"
  node_type      = "cache.t4g.medium"

  num_cache_clusters = 3
  subnet_ids         = module.subnets.private_subnet_ids
  security_group_ids = [module.cache_sg.security_group_id]

  log_delivery_configuration = [{
    destination      = aws_cloudwatch_log_group.cache.name
    destination_type = "cloudwatch-logs"
    log_type         = "slow-log"
  }]

  tags = {
    Environment = "prod"
    ManagedBy   = "terraform"
  }
}
```

## Purpose

Creates an ElastiCache replication group or cluster resources, subnet group, parameter
group, security group rules, and optional users/logging according to the inputs.

## Prerequisites and permissions

Provide a VPC, private subnets, and client security-group IDs. The deployer needs
ElastiCache, EC2 security-group, subnet, and KMS permissions where enabled. Clients
must be able to reach the selected engine port from approved security groups.

## Implementation steps and configuration

Choose `engine`, version, node type/count, subnet group, encryption, auth token, and
maintenance/backup windows. Keep auth values in Secrets Manager and enable transit and
at-rest encryption. Multi-AZ/failover settings must match the engine and size. The
module does not create application cache invalidation logic.

## Composition, outputs, and operations

Feed `module.vpc.id`, private subnet IDs, and `module.cache_sg.id`; consumers use primary,
reader, configuration endpoint, port, ARN, and security-group outputs in applications
and IAM. Plan before apply and destroy only after clients are redirected. Pin releases;
test engine upgrades in a disposable environment. Troubleshoot subnet/AZ coverage,
security-group ingress, auth, engine compatibility, quotas, and KMS policy.

Validate client failover and TLS behavior before release. Cache contents and application
invalidation are outside this module.

`terraform-docs` generates the variable/output tables in CI.
<!-- BEGIN_TF_DOCS -->
<!-- END_TF_DOCS -->
