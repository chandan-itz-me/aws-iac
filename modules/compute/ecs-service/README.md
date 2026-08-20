# compute/ecs-service

Creates an ECS task definition and service, with optional execution and task IAM roles,
a CloudWatch log group and Application Auto Scaling policies. Container definitions are
declared as a typed map and rendered to JSON, so callers never hand-write the container
document. The cluster, load balancer and networking resources are supplied by other modules.

## Usage

```hcl
module "ecs_service" {
  source = "git::https://github.com/chandan-itz-me/aws-iac.git//modules/compute/ecs-service?ref=v1.0.0"

  name         = "prod-api"
  cluster_arn  = module.ecs_cluster.cluster_arn
  cluster_name = module.ecs_cluster.cluster_name

  cpu    = "512"
  memory = "1024"

  subnet_ids         = module.subnets.private_subnet_ids
  security_group_ids = [module.api_sg.security_group_id]

  container_definitions = {
    api = {
      image = "123456789012.dkr.ecr.eu-west-1.amazonaws.com/api:1.4.0"

      port_mappings = [{ containerPort = 8080 }]
      environment   = { LOG_LEVEL = "info" }
    }
  }

  load_balancers = [{
    target_group_arn = module.alb.target_group_arns["api"]
    container_name   = "api"
    container_port   = 8080
  }]

  enable_autoscaling = true

  autoscaling_policies = {
    cpu = {
      target_tracking = {
        target_value           = 60
        predefined_metric_type = "ECSServiceAverageCPUUtilization"
      }
    }
  }

  tags = {
    Environment = "prod"
    ManagedBy   = "terraform"
  }
}
```

## Purpose

Creates an ECS service and task definition, with optional load-balancer attachments,
service discovery, deployment settings, autoscaling, and circuit-breaker behavior.
The cluster, networking, container image, and IAM roles are supplied by the caller.

## Prerequisites and permissions

Create an ECS cluster, subnets, security groups, task execution/task roles, and any ALB
target group first. The deployer needs ECS, ELB, Application Auto Scaling, CloudWatch
Logs, and IAM PassRole permissions as enabled by the inputs.

## Implementation and configuration

Configure `cluster`, `name`, `task_definition`, `desired_count`, network settings, and
deployment limits. Set container definitions and log configuration carefully; keep
secrets in Secrets Manager or SSM references rather than plain Terraform values. Match
load-balancer container names/ports exactly. Autoscaling maps are optional and empty
maps create no scaling policy.

## Composition and outputs

Pass `module.ecs_cluster.arn`, `module.vpc_subnets.private_subnet_ids`,
`module.app_sg.id`, and `module.alb.target_group_arns` into the service. Consumers use
service ARN/name, task-definition ARN, and autoscaling outputs for alarms and releases.

## Operations

Plan and apply a saved plan, then verify deployment events and target health. Drain the
service before destroy. Pin module tags and review task-definition replacement on
upgrades. Troubleshoot image pulls, execution-role permissions, subnet IP exhaustion,
health-check mismatches, deployment circuit breakers, and missing PassRole.

`terraform-docs` generates the variable/output tables in CI.
<!-- BEGIN_TF_DOCS -->
<!-- END_TF_DOCS -->
