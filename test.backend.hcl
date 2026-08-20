bucket         = "REPLACE_WITH_UNIQUE_AWS_IAC_TEST_TFSTATE_BUCKET"
key            = "env/test/terraform.tfstate"
region         = "us-east-1"
dynamodb_table = "aws-iac-test-tflock"
encrypt        = true
