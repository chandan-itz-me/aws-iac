# security/iam-policy

Creates a customer managed IAM policy from either a supplied JSON document or a list of
structured statements rendered through `aws_iam_policy_document`. The policy can be
attached to any combination of roles, users and groups from within the module.

## Usage

```hcl
module "artifact_read" {
  source = "git::https://github.com/chandan-itz-me/aws-iac.git//modules/security/iam-policy?ref=v1.0.0"

  name        = "prod-artifact-read"
  description = "Read-only access to the artifact bucket"

  statements = [
    {
      sid       = "ListBucket"
      actions   = ["s3:ListBucket"]
      resources = [aws_s3_bucket.artifacts.arn]
    },
    {
      sid       = "ReadObjects"
      actions   = ["s3:GetObject"]
      resources = ["${aws_s3_bucket.artifacts.arn}/*"]
      conditions = [{
        test     = "StringEquals"
        variable = "s3:ExistingObjectTag/Public"
        values   = ["true"]
      }]
    }
  ]

  role_names = [module.app_role.role_name]

  tags = {
    Environment = "prod"
    ManagedBy   = "terraform"
  }
}
```

## Purpose

Builds an IAM policy from JSON or typed statements, creates the managed policy, and can
attach it to named roles, users, or groups.

## Prerequisites and permissions

Define least-privilege actions, resources, and conditions. The deployer needs IAM policy
create/update/delete and attachment permissions. Attachment names refer to identities
already present; this module does not create roles or users.

## Implementation steps and configuration

Set name/path/description, choose `policy_json` or `statements`, and provide only the
role/user/group attachment maps needed. Review wildcard actions/resources, permissions
boundaries, and cross-account principals before apply. Empty attachment lists create a
standalone managed policy.

## Composition and outputs

Feed `module.iam_role.role_name` into `role_names`, or use the policy ARN in an external
role module. Consumers use ARN, ID, name, rendered policy, and attachment counts for
auditing and dependency checks.

## Operations

Plan/apply and review effective permissions with IAM analysis. Detach before destroy.
Pin tags and test policy/provider upgrades. Troubleshoot invalid JSON, policy size,
unknown identity names, unsupported actions, and missing IAM attachment permissions.

Validate policies with IAM Access Analyzer or an equivalent review. The module cannot
infer an application's minimum permissions.

`terraform-docs` generates the variable/output tables in CI.
<!-- BEGIN_TF_DOCS -->
<!-- END_TF_DOCS -->
