# compute/ec2-instance

Launches one or more identically configured EC2 instances with encrypted storage and
IMDSv2 enforced. The AMI can be supplied directly or resolved from an SSM parameter,
and an instance profile can be created from an existing role. Standalone EBS volumes
are managed separately from the instance so they survive replacement.

## Usage

```hcl
module "app_servers" {
  source = "git::https://github.com/chandan-itz-me/aws-iac.git//modules/compute/ec2-instance?ref=v1.0.0"

  name           = "prod-app"
  instance_count = 2
  instance_type  = "m6i.large"

  ami_ssm_parameter      = "/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64"
  subnet_ids             = module.vpc_subnets.private_subnet_ids
  vpc_security_group_ids = [aws_security_group.app.id]

  create_iam_instance_profile = true
  iam_role_name               = aws_iam_role.app.name

  root_block_device = {
    volume_size = 100
    kms_key_id  = aws_kms_key.ebs.arn
  }

  additional_ebs_volumes = {
    data = {
      device_name = "/dev/xvdf"
      size        = 500
      kms_key_id  = aws_kms_key.ebs.arn
    }
  }

  tags = {
    Environment = "prod"
    ManagedBy   = "terraform"
  }
}
```

## Purpose

Creates one EC2 instance and its launch-time storage/network settings. It consumes an
existing subnet, security groups, AMI, and optional instance profile; it does not create
the VPC or manage software after boot.

## Prerequisites and permissions

Choose an AMI compatible with the instance type and region, and provide a subnet and
security groups. The deployer needs EC2 describe/create/modify/delete permissions and
`iam:PassRole` when an instance profile is supplied. Use SSM rather than long-lived SSH
keys where possible.

## Implementation and configuration

Set `name`, `ami`, `instance_type`, `subnet_id`, and security-group inputs first. Tune
`root_block_device`, `ebs_block_devices`, `user_data`, `metadata_options`, and tags for
the workload. Keep `associate_public_ip_address` false for private workloads and enable
encrypted EBS with a customer KMS key where required. Names, AMIs, and root-device
changes can replace the instance; review that in every plan.

## Composition and outputs

Pass `module.vpc_subnets.private_subnet_ids["a"]` and `module.app_sg.id` into this
module. Use the instance ID, ARN, private/public IP, availability zone, and primary
network-interface outputs for SSM, alarms, DNS, or downstream attachment modules.

## Operations and lifecycle

Run init, validate, plan, and apply a saved plan. Before destroy, remove DNS and drain
clients. Pin release tags and test provider upgrades in non-production. Troubleshoot
invalid AMIs, subnet exhaustion, blocked SSH/SSM, missing PassRole, and user-data boot
failures through instance system logs. This module does not provide HA by itself.

`terraform-docs` generates the variable/output tables in CI.
<!-- BEGIN_TF_DOCS -->
<!-- END_TF_DOCS -->
