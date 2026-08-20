# Development environment values. Replace the state bucket name in dev.backend.hcl.
aws_region   = "us-east-1"
project_name = "aws-iac"
environment  = "dev"

vpc_cidr = "10.10.0.0/16"
public_subnets = {
  dev-public-1 = {
    cidr_block        = "10.10.1.0/24"
    availability_zone = "us-east-1a"
  }
  dev-public-2 = {
    cidr_block        = "10.10.2.0/24"
    availability_zone = "us-east-1b"
  }
}
private_subnets = {
  dev-private-1 = {
    cidr_block        = "10.10.11.0/24"
    availability_zone = "us-east-1a"
  }
  dev-private-2 = {
    cidr_block        = "10.10.12.0/24"
    availability_zone = "us-east-1b"
  }
}
database_subnets = {}
nat_gateway_ids  = {}

artifact_bucket_name    = "REPLACE_WITH_GLOBALLY_UNIQUE_DEV_ARTIFACT_BUCKET"
lambda_name             = "aws-iac-dev-handler"
lambda_filename         = "lambda.zip"
lambda_source_code_hash = "REPLACE_WITH_BASE64_SHA256"
lambda_environment_variables = {
  ENVIRONMENT = "dev"
}

# The backend is bootstrapped separately before the root state is migrated.
state_backends = {}
