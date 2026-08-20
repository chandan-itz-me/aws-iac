# security/acm-certificate

Requests an ACM certificate for a primary domain plus subject alternative names, or
imports an externally issued certificate when `import_certificate` is set. When
`validate_certificate` is enabled the module writes the Route53 validation records and
blocks until ACM has issued the certificate, resolving hosted zones per domain.

## Usage

```hcl
module "certificate" {
  source = "git::https://github.com/chandan-itz-me/aws-iac.git//modules/security/acm-certificate?ref=v1.0.0"

  name        = "prod-public"
  domain_name = "app.example.com"

  subject_alternative_names = ["*.app.example.com"]

  validate_certificate = true
  zone_id              = data.aws_route53_zone.public.zone_id

  tags = {
    Environment = "prod"
    ManagedBy   = "terraform"
  }
}
```

## Purpose

Requests or imports an ACM certificate, optionally creates Route 53 DNS validation
records, and waits for validation when configured. It does not register domains.

## Prerequisites and permissions

For DNS validation, own the hosted zone and provide `zone_id`/`zone_ids`; for imported
certificates provide the private key, body, and optional chain securely. The deployer
needs ACM, Route 53 record, and tagging permissions. Public certificates must use a
supported regional/global placement for their consumer.

## Implementation steps and configuration

Set domain/SANs, validation method, algorithm, and create/import mode. Prefer DNS
validation, enable overwrite only in a controlled zone, and keep private key material
out of committed variables and state workflows where possible. Certificate replacement
can affect listeners if consumers do not tolerate ARN changes.

## Composition and outputs

Pass `module.route53.zone_id` and feed the certificate ARN into ALB, CloudFront, or API
Gateway. Use ARN, ID, status, validation options/FQDNs, and expiry output for DNS and
expiry monitoring.

## Operations

Plan/apply and verify issuance before attaching consumers. Remove dependent listeners
before destroy. Pin tags and review validation changes on upgrades. Troubleshoot DNS
delegation, wrong region, SAN limits, private-key format, and certificate status.

Validate renewal and consumer-region placement. DNS ownership and registrar delegation
remain external dependencies.

`terraform-docs` generates the variable/output tables in CI.
<!-- BEGIN_TF_DOCS -->
<!-- END_TF_DOCS -->
