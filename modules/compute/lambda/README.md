# compute/lambda

Creates a Lambda function from a local zip, an S3 object or a container image. The
execution role and CloudWatch log group are created by the module by default, so
retention and encryption are explicit rather than inherited from AWS defaults.
Aliases, function URLs, invoke permissions and event source mappings are optional.

## Usage

```hcl
module "processor" {
  source = "git::https://github.com/chandan-itz-me/aws-iac.git//modules/compute/lambda?ref=v1.0.0"

  name    = "prod-order-processor"
  runtime = "python3.12"
  handler = "app.handler"

  s3_bucket = aws_s3_bucket.artifacts.id
  s3_key    = "order-processor/v1.0.0.zip"

  memory_size = 1024
  timeout     = 60

  environment_variables = {
    TABLE_NAME = aws_dynamodb_table.orders.name
  }

  vpc_config = {
    subnet_ids         = module.vpc_subnets.private_subnet_ids
    security_group_ids = [aws_security_group.lambda.id]
  }

  log_retention_in_days = 90
  inline_policy_json    = data.aws_iam_policy_document.orders.json

  event_source_mappings = {
    orders = {
      event_source_arn = aws_sqs_queue.orders.arn
      batch_size       = 10
    }
  }

  tags = {
    Environment = "prod"
    ManagedBy   = "terraform"
  }
}
```

## Purpose

Creates a Lambda function and its package/configuration resources, with optional
aliases, versions, event source mappings, permissions, URLs, layers, VPC settings, and
logging controls represented by the module inputs.

## Prerequisites and permissions

Provide source package or image settings, a compatible runtime, and an execution role.
The deployer needs Lambda, IAM PassRole, CloudWatch Logs, and EC2 network-interface
permissions when VPC access is enabled. Event source and destination services also need
their respective permission resources.

## Implementation and configuration

Set `function_name`, handler/runtime or image, memory, timeout, environment, and role.
Use `source_code_hash` for package rollouts, reserved concurrency for noisy neighbors,
and VPC subnets/security groups only when necessary. Keep secrets out of environment
values; reference Secrets Manager or SSM. Optional maps are empty by default.

## Composition and outputs

Pass `module.iam_role.role_arn`, `module.vpc_subnets.private_subnet_ids`, and
`module.app_sg.id`; feed the function ARN into S3/SNS/EventBridge notifications or
API Gateway integrations. Consumers use function ARN/name/version, invoke ARN, and
log-group outputs for permissions, alarms, and deployment aliases.

## Operations

Plan and apply a saved plan, invoke a smoke test, and inspect logs and metrics. Remove
event sources before destroy. Pin tags and review replacement/version behavior on
upgrades. Troubleshoot package architecture, handler names, execution-role access,
VPC NAT/DNS, timeout limits, and missing trigger permissions.

`terraform-docs` generates the variable/output tables in CI.
<!-- BEGIN_TF_DOCS -->
<!-- END_TF_DOCS -->
