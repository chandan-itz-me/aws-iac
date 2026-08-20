# compute/asg

Creates a launch template and an auto scaling group with encrypted block devices,
IMDSv2 enforced and rolling instance refresh enabled by default. Supports fixed
instance types, attribute-based instance selection and mixed On-Demand/Spot policies.
Scaling policies and scheduled actions are driven from maps so callers stay declarative.

## Usage

```hcl
module "app_asg" {
  source = "git::https://github.com/chandan-itz-me/aws-iac.git//modules/compute/asg?ref=v1.0.0"

  name          = "prod-app"
  ami           = data.aws_ami.al2023.id
  instance_type = "m6i.large"

  subnet_ids             = module.vpc_subnets.private_subnet_ids
  vpc_security_group_ids = [aws_security_group.app.id]
  target_group_arns      = [aws_lb_target_group.app.arn]

  min_size         = 2
  max_size         = 10
  desired_capacity = 2

  health_check_type = "ELB"

  mixed_instances_policy = {
    instances_distribution = {
      on_demand_base_capacity                  = 2
      on_demand_percentage_above_base_capacity = 0
      spot_allocation_strategy                 = "price-capacity-optimized"
    }
    overrides = [
      { instance_type = "m6i.large" },
      { instance_type = "m5.large" },
    ]
  }

  scaling_policies = {
    cpu = {
      target_tracking = {
        target_value           = 60
        predefined_metric_type = "ASGAverageCPUUtilization"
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

Creates an EC2 launch template, Auto Scaling group, target-group attachments, and
optional target-tracking, step, or scheduled scaling resources. The module does not
create a VPC, subnets, IAM role, or load balancer; pass those dependencies in.

## Prerequisites and permissions

Provide an AMI, instance type or requirements, subnets, and security groups. An existing
instance profile is required when workloads need AWS access. The deployer needs EC2,
Auto Scaling, and IAM read/PassRole permissions, plus ELB permissions when attaching
target groups. The AWS provider and credentials are configured by the caller.

## Implementation and configuration

1. Create the network, security groups, instance profile, and target groups.
2. Set `ami`, `instance_type` or `instance_requirements`, `vpc_security_group_ids`,
   `subnet_ids`, and capacity settings.
3. Add `user_data`, health checks, mixed instances, or scaling policies as required.
4. Plan and confirm launch-template replacement behavior before applying.

Keep `min_size`, `max_size`, and `desired_capacity` aligned with budget and availability.
Use an immutable AMI pipeline, encrypted EBS settings, metadata session controls, and
instance refresh settings. Scheduled scaling is optional and time-zone assumptions must
be documented. The module does not install agents or verify application health.

## Composition and outputs

Feed `module.vpc_subnets.private_subnet_ids` and `module.app_sg.id` into the group, and
feed `module.alb.target_group_arns` into `target_group_arns`. Consumers use the ASG ID,
name, launch template ID, and policy IDs for alarms, deployment automation, and ECS/ALB
integration. Confirm output names in the generated table below.

## Operations

Run `terraform init`, `terraform validate`, and `terraform plan -out=tfplan`; review
capacity, replacement, and IAM changes before `terraform apply tfplan`. Destroy only
after draining traffic and confirming instances are disposable. Pin a release tag and
test Terraform/provider upgrades in a non-production account. For failures, check AMI
architecture, subnet IP capacity, IAM PassRole, quota, health-check paths, and target
group registration. An empty target-group list means no attachment is created.

`terraform-docs` generates the variable/output tables in CI.
<!-- BEGIN_TF_DOCS -->
<!-- END_TF_DOCS -->
