# Production environment values. Replace the state bucket name in prod.backend.hcl.
aws_region   = "us-east-1"
project_name = "aws-iac"
environment  = "prod"

vpc_cidr = "10.30.0.0/16"
public_subnets = {
  prod-public-1 = {
    cidr_block        = "10.30.1.0/24"
    availability_zone = "us-east-1a"
  }
  prod-public-2 = {
    cidr_block        = "10.30.2.0/24"
    availability_zone = "us-east-1b"
  }
}
private_subnets = {
  prod-private-1 = {
    cidr_block        = "10.30.11.0/24"
    availability_zone = "us-east-1a"
  }
  prod-private-2 = {
    cidr_block        = "10.30.12.0/24"
    availability_zone = "us-east-1b"
  }
}
database_subnets = {}
nat_gateway_ids  = {}

artifact_bucket_name    = "REPLACE_WITH_GLOBALLY_UNIQUE_PROD_ARTIFACT_BUCKET"
lambda_name             = "aws-iac-prod-handler"
lambda_filename         = "lambda.zip"
lambda_source_code_hash = "REPLACE_WITH_BASE64_SHA256"
lambda_environment_variables = {
  ENVIRONMENT = "prod"
}

state_backends = {}
