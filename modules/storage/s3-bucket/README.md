# storage/s3-bucket

Creates an S3 bucket using the discrete AWS provider v5 sub-resources rather than the
deprecated inline arguments. Public access is blocked, ownership is enforced, versioning
and encryption are on by default, and a `DenyInsecureTransport` statement is always merged
into the bucket policy. Lifecycle, logging, CORS, website, replication, notification and
object lock configurations are all optional.

## Usage

```hcl
module "artifacts" {
  source = "git::https://github.com/chandan-itz-me/aws-iac.git//modules/storage/s3-bucket?ref=v1.0.0"

  name        = "prod-build-artifacts"
  kms_key_arn = aws_kms_key.s3.arn

  lifecycle_rules = {
    expire-old-builds = {
      prefix = "builds/"
      transitions = [
        {
          days          = 30
          storage_class = "STANDARD_IA"
        }
      ]
      expiration = {
        days = 365
      }
      noncurrent_version_expiration = {
        noncurrent_days = 30
      }
      abort_incomplete_multipart_upload_days = 7
    }
  }

  logging_target_bucket = module.log_bucket.id
  logging_target_prefix = "s3/prod-build-artifacts/"

  tags = {
    Environment = "prod"
    ManagedBy   = "terraform"
  }
}
```

## Purpose

Creates an S3 bucket with public-access controls, ownership, versioning, server-side
encryption, and an always-on `DenyInsecureTransport` policy. Optional lifecycle,
logging, CORS, website, replication, notifications, and object lock are discrete
resources and are enabled only by their inputs.

## Prerequisites and permissions

Choose a globally unique `bucket` or use `bucket_prefix`. The deployer needs S3,
KMS, IAM replication-role, and destination-service permissions as configured. Bucket
names are global. Notification targets and replication roles must already be valid.

## Implementation steps and configuration

Set `name`, naming strategy, ownership/public-access controls, versioning, and SSE-S3 or
SSE-KMS. Add lifecycle rules for current/noncurrent data and incomplete uploads.
Configure CORS only for known origins, replication with versioning and a least-privilege
role, and object lock only at creation because it cannot be casually removed. Keep
`force_destroy` false for production. Website hosting does not by itself provide HTTPS.

## Composition and outputs

Feed `module.kms.key_arn`, log-bucket ID, Lambda/SQS/SNS ARNs, or replication destination
inputs from sibling modules. Use bucket ID/ARN, regional/global domain, region, hosted
zone ID, and optional website endpoint in CloudFront, Route 53, IAM, and applications.

## Operations

Run init, validate, plan, and apply a saved plan; upload a test object and verify policy,
encryption, lifecycle, and notifications. Empty optional maps disable those features.
Destroy only after emptying/retaining data intentionally. Pin tags and review provider
upgrades. Troubleshoot global-name conflicts, KMS/bucket policies, public-access block,
replication versioning, notification permissions, CORS origins, and object-lock rules.

`terraform-docs` generates the variable/output tables in CI.
<!-- BEGIN_TF_DOCS -->
<!-- END_TF_DOCS -->
