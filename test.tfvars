# Test environment values. Replace the state bucket name in test.backend.hcl.
aws_region   = "us-east-1"
project_name = "aws-iac"
environment  = "test"

vpc_cidr = "10.20.0.0/16"
public_subnets = {
  test-public-1 = {
    cidr_block        = "10.20.1.0/24"
    availability_zone = "us-east-1a"
  }
  test-public-2 = {
    cidr_block        = "10.20.2.0/24"
    availability_zone = "us-east-1b"
  }
}
private_subnets = {
  test-private-1 = {
    cidr_block        = "10.20.11.0/24"
    availability_zone = "us-east-1a"
  }
  test-private-2 = {
    cidr_block        = "10.20.12.0/24"
    availability_zone = "us-east-1b"
  }
}
database_subnets = {}
nat_gateway_ids  = {}

artifact_bucket_name    = "REPLACE_WITH_GLOBALLY_UNIQUE_TEST_ARTIFACT_BUCKET"
lambda_name             = "aws-iac-test-handler"
lambda_filename         = "lambda.zip"
lambda_source_code_hash = "REPLACE_WITH_BASE64_SHA256"
lambda_environment_variables = {
  ENVIRONMENT = "test"
}

state_backends = {}
