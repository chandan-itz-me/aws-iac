# AWS Terraform Module Library

A versioned, composable library of AWS Terraform modules. Modules are intentionally
small enough to compose into an environment repository while keeping security defaults
and provider requirements consistent. The root configuration is an example composition
of the modules, not a claim that every service is enabled in every environment.

## Repository Layout

```text
modules/
  networking/       VPC, subnets, security groups, NAT, Route 53, peering, endpoints
  compute/          EC2, autoscaling, Lambda, ECS, EKS
  storage/          S3, EFS
  database/         DynamoDB, RDS/Aurora, ElastiCache
  networking-edge/  ALB/NLB, CloudFront, API Gateway
  security/         IAM, KMS, ACM, Secrets Manager
  messaging/        SNS, SQS, EventBridge
  observability/    CloudWatch logs/alarms, CloudTrail
  state-backend/    S3 + DynamoDB remote-state bootstrap
```

Every module contains `main.tf`, `variables.tf`, `outputs.tf`, `versions.tf`, and a
terraform-docs-compatible `README.md`. Environment values such as CIDRs, account IDs,
regions, AMI IDs, and credentials belong in the consuming repository.

## Consuming A Module

Pin a release tag rather than a branch or commit while deploying:

```hcl
module "vpc" {
  source = "git::https://github.com/chandan-itz-me/aws-iac.git//modules/networking/vpc?ref=v1.0.0"

  name       = "platform"
  cidr_block = var.vpc_cidr

  tags = {
    Environment = var.environment
    ManagedBy   = "terraform"
  }
}
```

Use a release workflow such as `v1.0.0`, `v1.1.0`, and `v2.0.0`. Patch releases should
remain backward compatible; breaking input or output changes require a major release.

## Setup and prerequisites

Install Terraform at the version required by `terraform.tf` and use AWS provider
version constraints from the root and module `versions.tf` files. Also install Git,
TFLint, Trivy, terraform-docs, and pre-commit. Use a separate AWS account or sandbox
for first applies. Set the target region and confirm the account before changing state.

Authentication may use an AWS profile (`AWS_PROFILE`), IAM Identity Center/SSO
(`aws sso login`), environment variables, or an assumed role. Prefer short-lived SSO
or role credentials; do not put access keys, tokens, private keys, or secret values in
`*.tfvars`. The root provider is deliberately responsible for provider configuration.

Run the checks locally with:

```text
terraform fmt -check -recursive
pre-commit run --all-files
terraform init -backend=false
terraform validate
tflint --recursive
trivy config --severity HIGH,CRITICAL .
```

Run `terraform fmt -recursive` only when you intend to update formatting. CI also
regenerates the README variable and output tables with terraform-docs.

## Root composition

The root `*.tf` files are ready-to-use callers for every module in this repository.
Core networking, S3, Lambda, IAM, and CloudWatch logging callers are enabled from their
dedicated variables. The remaining service callers use opt-in `map(any)` configuration
variables that default to `{}`, so a resource is created only when its map has an entry.
This keeps one root composition capable of deploying a complete platform without
creating every possible AWS service by default.

For example, an SQS queue can be enabled from a `.tfvars` file:

```hcl
sqs_queues = {
  jobs = {
    name = "platform-dev-jobs"
  }
}
```

Add the module-specific inputs shown in that module's README to the map entry when
deploying the service. The root caller passes the required identity and naming inputs;
service-specific options remain owned by the underlying module.

## Environment configuration and state

The root uses an S3 backend. Each environment has a separate backend configuration:

```text
dev.backend.hcl   -> env/dev/terraform.tfstate + aws-iac-dev-tflock
test.backend.hcl  -> env/test/terraform.tfstate + aws-iac-test-tflock
prod.backend.hcl  -> env/prod/terraform.tfstate + aws-iac-prod-tflock
```

Replace the placeholder bucket names in those files with globally unique S3 bucket
names. Initialize and select an environment explicitly:

```text
terraform init -reconfigure -backend-config=dev.backend.hcl
terraform plan -var-file=dev.tfvars

terraform init -reconfigure -backend-config=test.backend.hcl
terraform plan -var-file=test.tfvars

terraform init -reconfigure -backend-config=prod.backend.hcl
terraform plan -var-file=prod.tfvars
```

`test.tfvars` is the correct Terraform filename. A file named `test.tffvars` is a typo
and compatibility copy for users or tooling that already references that spelling; it
is not the canonical input. Keep environment-specific CIDRs, AMI IDs, account IDs,
domains, and optional service maps in the matching file. Optional service maps default
to empty maps, so their resources are not created until an entry is supplied.

Use a distinct state key per environment and application, for example
`env/prod/platform/terraform.tfstate` and `env/prod/worker/terraform.tfstate`. Never
share one key between independent root configurations. Backend configuration is read
before variables, so bucket, key, region, and lock settings belong in the `.backend.hcl`
file or an equivalent pipeline argument.

### Bootstrap and migration

The backend bucket names currently present in the backend files are placeholders. The
state backend must exist before the first remote `terraform init`. From a temporary
working directory or this root with local state, apply
`modules/state-backend/s3-dynamodb-backend`, create one bucket/table per account or
approved shared backend, then replace the placeholders. Initialize with
`-backend-config=...` and use `terraform init -migrate-state` when moving an existing
local state file. Review the migration prompt and back up state first. The bootstrap
module cannot manage its own state remotely until that backend already exists.

For normal changes, use `terraform plan -out=tfplan -var-file=dev.tfvars`, review the
plan, and apply the saved plan with `terraform apply tfplan`. Destroy is an explicit
exception: run `terraform plan -destroy -var-file=dev.tfvars`, review dependencies and
data retention, then `terraform destroy -var-file=dev.tfvars`. Production destruction
requires an approved change and a state backup.

## IAM architecture

The caller supplies AWS credentials and provider aliases. The modules create only the
IAM resources declared in their own implementation: roles, instance profiles, managed
policy attachments, inline policies, KMS policies/grants, CloudTrail delivery roles,
and the state runner policy where enabled. Trust policies and permissions boundaries
are explicit inputs. Use least privilege, separate deployer and workload roles, restrict
`iam:PassRole`, and grant state access only to the CI role and approved operators.

## Composition patterns

Build dependencies from outputs rather than hard-coded IDs. Typical flow is VPC to
subnets and security groups, then ALB/ECS/EC2/EKS; KMS to S3/EFS/logs/secrets; S3 to
CloudFront or notifications; and IAM roles to Lambda, ASG, ECS, or CloudTrail. The
root service maps pass identity and naming inputs into child modules, while each module
README documents the output names consumers can use. Use data sources for resources
owned by another state and remote-state outputs for deliberate cross-state contracts.

## CI, testing, and security

Pull requests should run formatting, `terraform init -backend=false` and validation for
each module, TFLint, terraform-docs consistency, and Trivy configuration scanning.
Pre-commit should run the same checks before review. Test module contracts with minimal
fixtures and plan JSON where feasible; test destructive paths in an isolated account.
Review IAM, public access, encryption, network ingress, logging, retention, and secret
handling findings manually. No real AWS plan has been run for this repository, so the
documentation does not certify account permissions, quota availability, or provider
runtime behavior.

## Releases and upgrades

Tag releases as `vMAJOR.MINOR.PATCH` and consume immutable tags, not branches. Patch
releases fix documentation or compatible behavior; minor releases add compatible
inputs/outputs; major releases may rename resources or change defaults. Before upgrading,
read the module changelog or diff, run `terraform init -upgrade` in a branch, inspect
the plan for replacement, and test one non-production environment. Treat provider and
Terraform upgrades separately when possible.

For imports, use the resource address shown by the module source, run
`terraform import -var-file=... ADDRESS ID`, then plan until configuration and state
agree. For drift, refresh through a plan, identify the external change, and either
restore the declared configuration or update it intentionally. Do not edit state by
hand except as a reviewed recovery action.

## Troubleshooting

If init fails, check backend bucket region, credentials, bucket policy, lock table,
and the selected backend file. If a plan says a resource must be replaced, inspect
immutable names, object lock, encryption, subnet placement, and provider changes before
approving. Access denied usually identifies the missing caller permission in the AWS
error; also check `iam:PassRole`, KMS key policy, S3 bucket policy, and cross-account
trust. A service map with no entries creates nothing by design. A failed validation
record, quota error, unavailable AZ, or duplicate global name is an AWS/account
precondition, not something the module can infer.

## Production checklist

- Confirm account, region, profile/role, and backend key.
- Replace backend placeholders and verify state locking and versioning.
- Review the complete plan and all replacements.
- Enable encryption, logging, backups, retention, and alarms appropriate to the data.
- Restrict public access, security groups, IAM trust, and `iam:PassRole`.
- Validate quotas, AZ coverage, certificates, DNS, and cross-account permissions.
- Store the plan and approval evidence in CI; never publish state or secrets.
- Record the release tag, Terraform/provider versions, and rollback plan.
