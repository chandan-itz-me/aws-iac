# database/rds

Provisions either a single Amazon RDS instance or an Aurora cluster with its instances,
selected by `create_cluster`. Optionally manages the DB subnet group, parameter groups and
the enhanced monitoring IAM role. Defaults are hardened: storage encryption, deletion
protection, multi-AZ, IAM authentication and a Secrets Manager managed master password.

## Usage

```hcl
module "rds" {
  source = "git::https://github.com/chandan-itz-me/aws-iac.git//modules/database/rds?ref=v1.0.0"

  name            = "prod-orders"
  engine          = "postgres"
  engine_version  = "16.3"
  instance_class  = "db.m6g.large"
  database_name   = "orders"
  master_username = "app_admin"

  subnet_ids             = module.subnets.private_subnet_ids
  vpc_security_group_ids = [module.database_sg.security_group_id]

  enabled_cloudwatch_logs_exports = ["postgresql", "upgrade"]

  tags = {
    Environment = "prod"
    ManagedBy   = "terraform"
  }
}
```

## Purpose

Creates an RDS instance or Aurora cluster family resources, subnet/parameter groups,
security-group rules, monitoring roles, encryption, backups, and optional replicas as
represented by the module inputs.

## Prerequisites and permissions

Provide private subnets, a security-group strategy, engine/version, and credentials
through a secret-aware workflow. The deployer needs RDS, EC2, IAM PassRole for enhanced
monitoring, and KMS permissions when enabled. Database clients need only approved SG
ingress and database credentials.

## Implementation steps and configuration

Set engine, class, storage, subnet group, backup/maintenance windows, and HA/replica
settings. Enable encryption, deletion protection, backups, log exports, and monitoring
in production. Avoid `skip_final_snapshot` and public accessibility. Changing engine,
identifier, or storage can cause replacement or downtime; review the plan.

## Composition, outputs, and operations

Pass VPC subnet IDs and `module.db_sg.id`; use endpoint, address, port, ARN, identifier,
and cluster outputs in Secrets Manager, applications, and IAM. Plan/apply a saved plan,
run migrations separately, and destroy only with an approved data-retention decision.
Pin tags and test engine/provider upgrades. Troubleshoot subnet groups, parameter
compatibility, KMS, monitoring PassRole, quotas, DNS, and security-group reachability.

Validate backup restoration and connection failover before release. Schema migrations
and credential cutovers require a separate controlled workflow.

`terraform-docs` generates the variable/output tables in CI.
<!-- BEGIN_TF_DOCS -->
<!-- END_TF_DOCS -->
