# database/dynamodb

Creates a DynamoDB table that defaults to on-demand billing, point-in-time recovery,
KMS encryption and deletion protection. Global and local secondary indexes, TTL, streams
and global table replicas are driven from maps, and Application Auto Scaling targets and
target-tracking policies can be managed for provisioned tables.

## Usage

```hcl
module "sessions" {
  source = "git::https://github.com/chandan-itz-me/aws-iac.git//modules/database/dynamodb?ref=v1.0.0"

  name      = "prod-sessions"
  hash_key  = "pk"
  range_key = "sk"

  attributes = [
    { name = "pk", type = "S" },
    { name = "sk", type = "S" },
    { name = "gsi1pk", type = "S" },
  ]

  global_secondary_indexes = {
    gsi1 = {
      hash_key        = "gsi1pk"
      projection_type = "ALL"
    }
  }

  ttl_attribute_name = "expires_at"
  stream_enabled     = true
  kms_key_arn        = aws_kms_key.dynamodb.arn

  tags = {
    Environment = "prod"
    ManagedBy   = "terraform"
  }
}
```

When `autoscaling_enabled` is true the module manages a separate table resource that
ignores changes to `read_capacity`, `write_capacity` and `global_secondary_index`, so
Application Auto Scaling owns capacity after creation.

## Purpose

Creates a DynamoDB table with the configured keys, indexes, billing/capacity settings,
TTL, streams, point-in-time recovery, encryption, and optional replica settings.

## Prerequisites and permissions

Choose a unique table name and define the partition key plus any sort key and indexes.
The deployer needs DynamoDB create/update/delete, tagging, KMS, and replica permissions
when those features are enabled. Application roles need only the table actions they use.

## Implementation steps and configuration

Set the table identity and attribute/key maps, then choose `billing_mode` or provisioned
capacity. Enable point-in-time recovery, encryption, TTL, and streams deliberately.
Indexes must use attributes declared in the table schema. Avoid `force_destroy` for
production data and confirm replica regions and capacity before apply.

## Composition, outputs, and operations

Pass `module.kms.key_arn` for customer encryption and use table ARN/name/ID plus stream
ARN outputs in Lambda event sources, IAM policies, or application configuration. Run
init, validate, plan, and apply a saved plan; back up or export data before destroy.
Pin tags and review index/table replacement during upgrades. Common failures are key
schema mismatches, unavailable replica regions, throttling, KMS access, and quotas.

Validate key and index changes against a fixture before release. Data migrations and
stream-consumer behavior remain outside this module.

`terraform-docs` generates the variable/output tables in CI.
<!-- BEGIN_TF_DOCS -->
<!-- END_TF_DOCS -->
