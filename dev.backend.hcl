bucket         = "REPLACE_WITH_UNIQUE_AWS_IAC_DEV_TFSTATE_BUCKET"
key            = "env/dev/terraform.tfstate"
region         = "us-east-1"
dynamodb_table = "aws-iac-dev-tflock"
encrypt        = true
