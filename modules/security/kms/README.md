# security/kms

Creates a KMS key, its aliases and optional grants with a least privilege key policy
built from the current account root plus explicit administrator, user, service user and
service principal lists. Set `create_replica` with `primary_key_arn` to provision a
multi-region replica in the current region instead of a new primary key.

## Usage

```hcl
module "kms" {
  source = "git::https://github.com/chandan-itz-me/aws-iac.git//modules/security/kms?ref=v1.0.0"

  name        = "prod-app"
  description = "Encrypts application data at rest"
  aliases     = ["prod/app"]

  key_administrators = [module.platform_admin_role.role_arn]
  key_users          = [module.app_role.role_arn]

  service_principals = [
    {
      name        = "logs.amazonaws.com"
      via_service = "logs.eu-west-1.amazonaws.com"
    }
  ]

  tags = {
    Environment = "prod"
    ManagedBy   = "terraform"
  }
}
```

## Purpose

Creates a customer KMS key or replica, aliases, key policy, and optional grants. It
supports key administrators, users, service users, and explicit service principals.

## Prerequisites and permissions

Design administrators, users, services, and grants before creation. The deployer needs
KMS key/alias/grant and IAM policy permissions. Key policies must allow both the account
administrators and consuming AWS services; a policy mistake can lock out the key.

## Implementation steps and configuration

Set usage/spec, rotation, deletion window, multi-region/replica settings, policy inputs,
aliases, and grants. Prefer rotation and a nonzero deletion window; separate admin and
cryptographic-use principals. Treat aliases as stable application handles. Replicas
require a multi-region primary and supported region.

## Composition and outputs

Pass `module.kms.key_arn` to S3, EFS, RDS, logs, secrets, and state backend modules.
Use key ID/ARN, aliases, policy, and grant IDs in service configuration and audits.

## Operations

Plan/apply and test encrypt/decrypt through each consumer. Schedule deletion only after
retention approval. Pin releases and review policy/default changes on upgrades. Common
failures are key-policy denial, replica constraints, alias collision, grant limits,
and service-principal region conditions.

Validate every consumer with a non-production key and retain policy backups. Deletion
is delayed but irreversible after the waiting period.

`terraform-docs` generates the variable/output tables in CI.
<!-- BEGIN_TF_DOCS -->
<!-- END_TF_DOCS -->
