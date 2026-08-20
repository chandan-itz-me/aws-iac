# networking-edge/alb

Creates an application or network load balancer together with its target groups,
listeners, listener rules and optional extra certificates. Listener default actions
support forward, weighted forward, redirect, fixed response and Cognito/OIDC
authentication. Deletion protection, invalid header dropping and a TLS 1.2+ SSL
policy are enabled by default. `internal` defaults to `true`; set it to `false`
explicitly to expose the load balancer to the internet.

## Usage

```hcl
module "alb" {
  source = "git::https://github.com/chandan-itz-me/aws-iac.git//modules/networking-edge/alb?ref=v1.0.0"

  name               = "prod-public"
  load_balancer_type = "application"
  internal           = false
  vpc_id             = module.vpc.vpc_id
  subnet_ids         = module.vpc.public_subnet_ids
  security_group_ids = [aws_security_group.alb.id]

  access_logs = {
    bucket = aws_s3_bucket.logs.id
    prefix = "alb"
  }

  target_groups = {
    api = {
      port        = 8080
      protocol    = "HTTP"
      target_type = "ip"

      health_check = {
        path    = "/healthz"
        matcher = "200"
      }
    }
  }

  listeners = {
    http = {
      port     = 80
      protocol = "HTTP"

      default_action = {
        type     = "redirect"
        redirect = {}
      }
    }

    https = {
      port            = 443
      protocol        = "HTTPS"
      certificate_arn = module.certificate.arn

      default_action = {
        type             = "forward"
        target_group_key = "api"
      }
    }
  }

  listener_rules = {
    admin = {
      listener_key = "https"
      priority     = 100

      conditions = [{
        path_patterns = ["/admin/*"]
      }]

      action = {
        type             = "forward"
        target_group_key = "api"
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

Creates an Application or Network Load Balancer, target groups, listeners, certificates,
rules, and optional access/connection logging defined by the inputs.

## Prerequisites and permissions

Provide at least two suitable subnets, security groups for an ALB, target definitions,
and ACM certificate ARNs for TLS listeners. The deployer needs ELBv2, EC2 security-group,
ACM read, S3 logging, and tagging permissions as enabled.

## Implementation steps and configuration

Set `name`, load-balancer type/scheme, subnets, security groups, target groups, listener
defaults, and listener rules. Redirect HTTP to HTTPS, use modern SSL policies, constrain
health checks, and log to a dedicated private bucket. Listener rule priorities must be
unique; target registration is not application readiness.

## Composition and outputs

Feed subnet/security-group outputs from networking and ECS/ASG/Lambda target outputs into
target groups and attachments. Use DNS name, hosted-zone ID, ARN, target-group ARNs,
listener ARNs, and rule ARNs in Route 53, CloudFront, alarms, and services.

## Operations

Plan/apply, verify target health and TLS, then drain targets before destroy. Pin tags and
review listener replacement on upgrades. Troubleshoot certificate region/name, SG/NACL
reachability, health paths, target port, subnet AZ coverage, and log-bucket policy.

`terraform-docs` generates the variable/output tables in CI.
<!-- BEGIN_TF_DOCS -->
<!-- END_TF_DOCS -->
