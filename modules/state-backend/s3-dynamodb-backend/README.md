# state-backend/s3-dynamodb-backend

Bootstraps the Terraform remote state backend itself: a versioned, encrypted and
public-access-blocked S3 bucket for state files plus a DynamoDB table for state
locking. Optionally creates a customer managed KMS key and a least-privilege IAM
policy for CI runners. The bucket policy denies non-TLS requests, bucket deletion
and unencrypted uploads.

## Usage

```hcl
module "state_backend" {
  source = "git::https://github.com/chandan-itz-me/aws-iac.git//modules/state-backend/s3-dynamodb-backend?ref=v1.0.0"

  name           = "acme-prod"
  bucket_name    = "acme-prod-tfstate"
  create_kms_key = true
  sse_algorithm  = "aws:kms"

  create_runner_policy = true
  state_key_prefix     = "env/prod"

  tags = {
    Environment = "prod"
    ManagedBy   = "terraform"
  }
}
```

## Backend block for consumers

```hcl
terraform {
  backend "s3" {
    bucket         = "acme-prod-tfstate"
    key            = "env/prod/terraform.tfstate"
    region         = "eu-west-1"
    dynamodb_table = "acme-prod-tflock"
    encrypt        = true
  }
}
```

The `backend_config` output returns these values so they can be rendered into a
backend file rather than copied by hand.

## Bootstrapping

The backend cannot store its own state before it exists. Apply this module once with
local state, then add the `backend "s3"` block above and run
`terraform init -migrate-state` to move the local state file into the new bucket.
Keep the resulting `terraform.tfstate` backup out of version control.

On Terraform 1.10 and later, `use_lockfile = true` in the backend block provides S3
native locking and removes the need for the DynamoDB table entirely. Set
`create_dynamodb_table = false` when adopting it.

## Purpose

Bootstraps an encrypted/versioned S3 state bucket, optional access logging and object
lock, a DynamoDB lock table, an optional KMS key/alias, and an optional runner IAM
policy. It is a bootstrap module and cannot use the backend it creates until a later
initialization.

## Prerequisites and permissions

Use temporary local state and an administrative bootstrap role with S3, DynamoDB, KMS,
IAM, and tagging permissions. Choose globally unique bucket/table names and decide
whether one backend is shared or each account/environment owns one.

## Implementation steps and configuration

Set `name`, bucket strategy, SSE/KMS, lock table billing/protection/recovery, state key
prefix/key, and retention/object-lock settings. Keep `force_destroy` false and enable
versioning, encryption, deletion protection, and point-in-time recovery for production.
Apply once locally, capture `backend_config`, replace placeholder backend files, then
run root `terraform init -migrate-state` after reviewing the migration.

## Composition and outputs

Use `bucket_id`, region, table name/ARN, KMS ARN, runner policy ARN, and `backend_config`
to generate environment backend configuration. The root uses S3; key strategy must
separate environment and application state, for example `env/prod/platform.tfstate`.

## Operations, upgrades, and recovery

Plan/apply the bootstrap before any remote root initialization. Do not destroy it while
consumers use the backend. Pin release tags and test Terraform/provider upgrades with
an isolated state copy. Troubleshoot placeholder names, region mismatch, lock-table
permissions, KMS policy, migration prompts, and S3 bucket policy. Recover from drift
using versioned state objects and a reviewed state restore, never ad hoc deletion.

`terraform-docs` generates the variable/output tables in CI.
<!-- BEGIN_TF_DOCS -->
<!-- END_TF_DOCS -->
