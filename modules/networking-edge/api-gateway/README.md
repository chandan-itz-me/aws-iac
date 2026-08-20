# networking-edge/api-gateway

Creates either an API Gateway v2 API (HTTP or WEBSOCKET) with its integrations,
routes, authorizers, stage, VPC link and optional custom domain, or an API Gateway
v1 REST API driven by an OpenAPI document. Access logging to CloudWatch is enabled
by default and custom domains are pinned to a TLS 1.2 security policy.

## Usage

```hcl
module "api" {
  source = "git::https://github.com/chandan-itz-me/aws-iac.git//modules/networking-edge/api-gateway?ref=v1.0.0"

  name     = "prod-orders"
  protocol = "HTTP"

  cors_configuration = {
    allow_methods = ["GET", "POST"]
    allow_origins = [var.public_origin]
    allow_headers = ["authorization", "content-type"]
  }

  integrations = {
    orders = {
      integration_type       = "AWS_PROXY"
      integration_uri        = aws_lambda_function.orders.invoke_arn
      payload_format_version = "2.0"
    }
  }

  authorizers = {
    jwt = {
      authorizer_type  = "JWT"
      identity_sources = ["$request.header.Authorization"]

      jwt_configuration = {
        audience = [var.oidc_audience]
        issuer   = var.oidc_issuer
      }
    }
  }

  routes = {
    "GET /orders" = {
      integration_key    = "orders"
      authorizer_key     = "jwt"
      authorization_type = "JWT"
    }
  }

  lambda_permissions = {
    orders = {
      function_name = aws_lambda_function.orders.function_name
    }
  }

  tags = {
    Environment = "prod"
    ManagedBy   = "terraform"
  }
}
```

## Purpose

Creates HTTP or REST API Gateway resources, integrations, routes/methods, stages,
authorizers, VPC links, custom domains/mappings, logging, and Lambda permissions where
configured. Backend workloads are separate.

## Prerequisites and permissions

Provide integration URIs, Lambda ARNs/permissions, VPC subnets for VPC links, and ACM
certificates for custom domains. The deployer needs API Gateway, Lambda, IAM PassRole,
EC2, Route 53, and CloudWatch Logs permissions as applicable.

## Implementation steps and configuration

Choose `protocol`, integrations, routes, stage deployment/auto-deploy, throttling,
authorization, CORS, access logs, and domain settings. Disable the default endpoint
when custom/private access is required. Keep access logs free of secrets and use
explicit authorizers; an empty route map creates no application route.

## Composition and outputs

Feed Lambda invoke ARNs or ALB/VPC-link targets from sibling modules and API domain
outputs into Route 53. Consumers use API/stage ARN, endpoint, invoke URL, integration
and authorizer IDs, and log-group outputs for clients and IAM.

## Operations

Plan/apply, invoke representative routes, and inspect access/execution logs. Remove
custom mappings and clients before destroy. Pin releases and review deployment mode on
upgrades. Troubleshoot integration URI format, Lambda permission, stage deployment,
authorizer identity, VPC-link networking, throttling, and certificate validation.

`terraform-docs` generates the variable/output tables in CI.
<!-- BEGIN_TF_DOCS -->
<!-- END_TF_DOCS -->
