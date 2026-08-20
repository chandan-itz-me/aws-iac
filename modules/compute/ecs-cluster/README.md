# compute/ecs-cluster

Creates an ECS cluster with Container Insights enabled, Fargate capacity providers and
optional EC2 capacity providers backed by existing auto scaling groups. Execute-command
sessions are encrypted and logged to a module-created CloudWatch log group by default.
Services are deliberately kept in a separate module so they can be deployed independently.

## Usage

```hcl
module "ecs_cluster" {
  source = "git::https://github.com/chandan-itz-me/aws-iac.git//modules/compute/ecs-cluster?ref=v1.0.0"

  name = "prod-platform"

  execute_command_kms_key_id = aws_kms_key.ecs.arn
  log_kms_key_arn            = aws_kms_key.logs.arn

  default_capacity_provider_strategy = [
    {
      capacity_provider = "FARGATE"
      weight            = 1
      base              = 2
    },
    {
      capacity_provider = "FARGATE_SPOT"
      weight            = 4
    },
  ]

  tags = {
    Environment = "prod"
    ManagedBy   = "terraform"
  }
}
```

## Purpose

Creates an ECS cluster and optional cluster-level capacity providers, settings, and
logging configuration. Tasks, services, networking, and execution roles are separate
concerns and should be composed explicitly.

## Prerequisites and permissions

Select the capacity model and logging destinations before deployment. The deployer needs
ECS cluster and IAM read/PassRole permissions, plus CloudWatch Logs permissions when
logging is enabled. The provider, region, and credentials come from the caller.

## Implementation and configuration

Set `name`, then configure `capacity_providers`, `default_capacity_provider_strategy`,
`container_insights`, and execute-command/logging settings supported by the module.
Prefer Container Insights and encrypted log groups in production. Match capacity
providers to the launch type used by ECS services; an empty optional map leaves that
feature unmanaged.

## Composition and outputs

Pass `module.ecs_cluster.id` or ARN and the cluster name into `ecs-service`. Use the
cluster ID, ARN, name, and capacity-provider outputs for service definitions, alarms,
and deployment automation. Do not assume this module creates worker capacity.

## Operations and troubleshooting

Validate and plan before apply; inspect capacity strategy changes because they affect
service placement. Destroy services before the cluster. Pin tags and test provider
upgrades. Common failures are unsupported capacity providers, missing PassRole, log
group permissions, and services referencing a different cluster.

Validate capacity-provider compatibility in CI and record the region and provider
versions with releases. This module does not create worker capacity or workloads.

`terraform-docs` generates the variable/output tables in CI.
<!-- BEGIN_TF_DOCS -->
<!-- END_TF_DOCS -->
