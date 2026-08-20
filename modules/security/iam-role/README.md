# security/iam-role

Creates an IAM role whose trust policy is either supplied verbatim as JSON or generated
from structured inputs covering service, AWS, SAML federated and OIDC web identity
principals. Managed and inline policies are attached from the module, and an optional
instance profile can be created for EC2 workloads.

## Usage

```hcl
module "irsa_role" {
  source = "git::https://github.com/chandan-itz-me/aws-iac.git//modules/security/iam-role?ref=v1.0.0"

  name        = "prod-app-irsa"
  description = "Role assumed by the app service account via EKS IRSA"

  oidc_trust = {
    provider_arn = aws_iam_openid_connect_provider.eks.arn
    audiences    = ["sts.amazonaws.com"]
    subjects     = ["system:serviceaccount:app:app-sa"]
  }

  managed_policy_arns = ["arn:${data.aws_partition.current.partition}:iam::aws:policy/ReadOnlyAccess"]

  inline_policies = {
    read-config = data.aws_iam_policy_document.read_config.json
  }

  tags = {
    Environment = "prod"
    ManagedBy   = "terraform"
  }
}
```

## Purpose

Creates an IAM role with composed trust policy, managed and inline policy attachments,
and an optional EC2 instance profile.

## Prerequisites and permissions

Define trusted services/accounts/federated subjects and the permissions boundary. The
deployer needs IAM role, policy attachment, instance-profile, and PassRole permissions.
Trust and permission policies are security-critical inputs and must be reviewed.

## Implementation steps and configuration

Set name/path/session duration, trust inputs or explicit policy JSON, managed policy ARNs,
inline policies, and `create_instance_profile` only for EC2. Restrict principals and
actions, use OIDC conditions for workload identity, and keep session duration bounded.
Empty policy maps create a role with only its trust policy.

## Composition and outputs

Pass `role_arn` to Lambda/ECS/EKS/CloudTrail and `instance_profile_name` to EC2/ASG.
Use role name, ID, unique ID, trust policy, and profile outputs in IAM policies and
auditing.

## Operations

Plan/apply, test assume-role from the intended principal, and detach policies before
destroy. Pin releases and inspect trust changes on upgrades. Troubleshoot trust
conditions, PassRole, boundary denial, OIDC issuer/audience, and profile propagation.

Validate both allowed and denied assume-role paths. Workload permissions and trust
policy design should be reviewed independently.

`terraform-docs` generates the variable/output tables in CI.
<!-- BEGIN_TF_DOCS -->
<!-- END_TF_DOCS -->
