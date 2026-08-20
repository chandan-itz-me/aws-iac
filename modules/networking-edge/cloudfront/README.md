# networking-edge/cloudfront

Creates a CloudFront distribution with a map of origins, optional failover origin
groups, a default cache behavior and any number of ordered cache behaviors. Modern
cache, origin request and response headers policies are preferred over legacy
forwarded values, and viewers are redirected to HTTPS with a TLS 1.2+ minimum
protocol version by default.

## Usage

```hcl
module "cdn" {
  source = "git::https://github.com/chandan-itz-me/aws-iac.git//modules/networking-edge/cloudfront?ref=v1.0.0"

  name    = "prod-web"
  aliases = [var.public_domain]

  acm_certificate_arn         = module.certificate.arn
  create_origin_access_control = true
  create_response_headers_policy = true

  origins = {
    site = {
      domain_name                      = aws_s3_bucket.site.bucket_regional_domain_name
      use_module_origin_access_control = true
    }

    api = {
      domain_name = module.alb.dns_name

      custom_origin_config = {
        origin_protocol_policy = "https-only"
      }
    }
  }

  default_cache_behavior = {
    target_origin_key = "site"
    cache_policy_id   = data.aws_cloudfront_cache_policy.optimized.id
  }

  ordered_cache_behaviors = [{
    path_pattern             = "/api/*"
    target_origin_key        = "api"
    allowed_methods          = ["GET", "HEAD", "OPTIONS", "PUT", "POST", "PATCH", "DELETE"]
    cache_policy_id          = data.aws_cloudfront_cache_policy.disabled.id
    origin_request_policy_id = data.aws_cloudfront_origin_request_policy.all_viewer.id
  }]

  custom_error_responses = [{
    error_code         = 404
    response_code      = 200
    response_page_path = "/index.html"
  }]

  tags = {
    Environment = "prod"
    ManagedBy   = "terraform"
  }
}
```

## Purpose

Creates CloudFront origin access control, cache and response-headers policies, and a
distribution with origins, behaviors, error responses, geo restrictions, and logging.

## Prerequisites and permissions

Provide origin domain/IDs, cache behaviors, and an ACM certificate in us-east-1 for
aliases. The deployer needs CloudFront, ACM read, WAF read, S3 policy, and tagging
permissions. Configure origin authorization at the origin as well as here.

## Implementation steps and configuration

Define `origins`, default/ordered behaviors, aliases, price class, protocol policy,
compression, logging, and geo restrictions. Use OAC for S3, HTTPS-only viewers and
origins, a WAF for public applications, and cache policies that exclude authorization
headers/cookies unless required. Distribution updates can take time.

## Composition and outputs

Use S3 regional domain, ALB DNS, or API endpoint outputs as origins; update the S3 bucket
policy for OAC. Feed distribution domain and hosted-zone ID to Route 53. Consumers use
distribution ID/ARN, status, ETag, policy IDs, and domain name.

## Operations

Plan/apply with `wait_for_deployment` chosen for pipeline behavior, then test cache,
TLS, headers, and invalidation. Destroy only after DNS is moved. Pin tags and review
cache-policy replacements. Troubleshoot us-east-1 certificates, OAC policy, origin
TLS/DNS, behavior ordering, propagation, and WAF association.

`terraform-docs` generates the variable/output tables in CI.
<!-- BEGIN_TF_DOCS -->
<!-- END_TF_DOCS -->
