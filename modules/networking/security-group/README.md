# networking/security-group

Creates a single security group whose rules are driven entirely by input maps, using the
standalone `aws_vpc_security_group_ingress_rule` and `aws_vpc_security_group_egress_rule`
resources so every rule keeps a stable address and its own tags. No ingress is allowed by
default; egress must be opted into either per rule or through `default_egress_all`.

Toggling `create_before_destroy` moves the group between two resource addresses
(`aws_security_group.cbd` and `aws_security_group.this`) because Terraform requires the
lifecycle flag to be a literal. Changing it on an existing group replaces it.

## Usage

```hcl
module "app_security_group" {
  source = "git::https://github.com/chandan-itz-me/aws-iac.git//modules/networking/security-group?ref=v1.0.0"

  name        = "prod-app"
  description = "Application tier"
  vpc_id      = module.vpc.vpc_id

  ingress_rules = {
    https_from_alb = {
      description                  = "HTTPS from the load balancer"
      from_port                    = 443
      to_port                      = 443
      ip_protocol                  = "tcp"
      referenced_security_group_id = module.alb_security_group.security_group_id
    }
  }

  default_egress_all = true

  tags = {
    Environment = "prod"
    ManagedBy   = "terraform"
  }
}
```

## Purpose

Creates a security group and discrete ingress/egress rule resources from the supplied
rule maps. It does not infer application ports or attach itself to compute resources.

## Prerequisites and permissions

Provide a VPC ID and explicit CIDR, prefix-list, or source security-group rules. The
deployer needs EC2 security-group and tagging permissions. Prefer security-group
references over broad CIDRs and keep ingress empty unless required.

## Implementation steps and configuration

Set name, description, VPC, egress policy, and ingress/egress maps. Use descriptions,
protocol/port ranges, and IPv6 rules deliberately; avoid `0.0.0.0/0` for administration.
Reference this group from ALB, ECS, RDS, EFS, and endpoint modules.

## Composition and outputs

Pass `module.vpc.vpc_id` and consume `module.app_sg.id`, name, ARN, and rule IDs in
dependent modules. Outputs are stable handles, not evidence that traffic is reachable;
route tables and NACLs still apply.

## Operations

Plan/apply, verify effective rules, then remove dependent ENIs before destroy. Pin tags
and review provider changes. Troubleshoot wrong VPC, self-reference timing, duplicate
rules, IPv4/IPv6 mismatch, and missing source-group permissions.

Validate effective traffic and review rules with a least-privilege check. Network ACLs,
routing, and host firewalls remain independent controls.

`terraform-docs` generates the variable/output tables in CI.
<!-- BEGIN_TF_DOCS -->
<!-- END_TF_DOCS -->
