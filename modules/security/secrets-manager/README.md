# security/secrets-manager

Creates a Secrets Manager secret with optional cross-region replicas, an initial secret
version, a resource policy and automatic rotation. The initial value comes from exactly
one of `secret_string`, `secret_map` or a generated `random_password`, and every
secret-bearing input and output is marked sensitive.

Set `ignore_secret_changes` when the value is rotated or edited outside Terraform: the
module then manages a version whose `secret_string` is covered by
`lifecycle { ignore_changes }`, so Terraform seeds the secret once and never overwrites
later values. Toggling this flag replaces the version resource, which recreates the
version from the configured input, so pick one mode per secret and keep it.

## Usage

```hcl
module "db_credentials" {
  source = "git::https://github.com/chandan-itz-me/aws-iac.git//modules/security/secrets-manager?ref=v1.0.0"

  name        = "prod/app/db"
  description = "Application database credentials"
  kms_key_id  = module.kms.key_arn

  generate_secret_string = true
  generated_secret_key   = "password"
  ignore_secret_changes  = true

  enable_rotation     = true
  rotation_lambda_arn = aws_lambda_function.rotate.arn

  rotation_rules = {
    automatically_after_days = 30
  }

  policy_principals = [module.app_role.role_arn]

  tags = {
    Environment = "prod"
    ManagedBy   = "terraform"
  }
}
```

## Purpose

Creates a Secrets Manager secret, optional generated password/version, replicas, resource
policy, and rotation configuration. Secret values are stored in Terraform state when
provided through `secret_string` or `secret_map`.

## Prerequisites and permissions

Choose a KMS key, replica regions, policy principals/actions, and rotation Lambda/rules.
The deployer needs Secrets Manager, KMS, IAM PassRole, and Lambda permissions as
applicable. Consumer roles need narrow `secretsmanager:GetSecretValue` and KMS decrypt.

## Implementation steps and configuration

Set `name`, description, recovery window, secret input or generation settings, replicas,
and rotation. Prefer generated values and external secret injection; set
`ignore_secret_changes` only with a deliberate ownership model. Enable rotation only
when the Lambda contract is complete. Do not print outputs containing secret values.

## Composition and outputs

Pass `module.kms.key_arn` and `module.iam_role.role_arn`; consumers use secret ARN/ID/name
and replica/rotation outputs in RDS, Lambda, ECS, and application configuration. The
generated secret output is sensitive and should remain protected.

## Operations

Plan/apply, validate retrieval and rotation, and wait through the recovery window or
explicitly restore before destroy. Pin releases and review version behavior on upgrades.
Troubleshoot KMS policy, replica region, rotation Lambda contract, resource policy,
version conflicts, and accidental state exposure.

Validate retrieval, rotation, replicas, and recovery. Terraform state can contain
configured secret values, so protect the backend and prefer external injection.

`terraform-docs` generates the variable/output tables in CI.
<!-- BEGIN_TF_DOCS -->
<!-- END_TF_DOCS -->
