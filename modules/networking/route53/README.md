# networking/route53

Manages a public or private hosted zone together with its records and health checks, or
attaches records to an existing zone when `create_zone` is false. Records support both
plain value sets and alias targets, plus weighted, latency, failover, geolocation and
multivalue routing policies. Private zones are created by supplying one or more VPC
associations.

## Usage

```hcl
module "route53" {
  source = "git::https://github.com/chandan-itz-me/aws-iac.git//modules/networking/route53?ref=v1.0.0"

  name = "example.internal"

  vpc_associations = [
    { vpc_id = module.vpc.vpc_id }
  ]

  records = {
    api = {
      name = "api.example.internal"
      type = "A"
      alias = {
        name                   = aws_lb.api.dns_name
        zone_id                = aws_lb.api.zone_id
        evaluate_target_health = true
      }
    }

    mail = {
      name    = "example.internal"
      type    = "MX"
      ttl     = 300
      records = ["10 mail.example.internal"]
    }
  }

  tags = {
    Environment = "prod"
    ManagedBy   = "terraform"
  }
}
```

## Purpose

Creates Route 53 hosted zones, records, health checks, and optional resolver/query
resources declared by the module inputs. Domain registration and certificate issuance
remain outside this module.

## Prerequisites and permissions

Provide zone names, delegation context, record values, and health-check targets. The
deployer needs Route 53 hosted-zone, record, health-check, and tagging permissions.
For public zones, update registrar or parent-zone delegation separately.

## Implementation steps and configuration

Create the zone, then add records and alias targets from ALB, CloudFront, API Gateway,
or S3 outputs. Use health checks and routing policies only with tested failover logic;
avoid low TTLs without an operational reason. Private zones require correct VPC
associations and resolver routing.

## Composition and outputs

Use `module.alb.dns_name`, `module.cloudfront.domain_name`, or API custom-domain outputs
as record targets. Consumers use zone ID, name servers, record FQDNs, and health-check
IDs for delegation and monitoring.

## Operations

Plan/apply and verify DNS from authoritative resolvers. Destroy records before zones and
coordinate delegation. Pin releases; troubleshoot delegation, alias zone IDs, private
VPC association, routing-policy identifiers, and propagation delays.

`terraform-docs` generates the variable/output tables in CI.
<!-- BEGIN_TF_DOCS -->
<!-- END_TF_DOCS -->
