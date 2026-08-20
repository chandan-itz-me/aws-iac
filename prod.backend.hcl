bucket         = "REPLACE_WITH_UNIQUE_AWS_IAC_PROD_TFSTATE_BUCKET"
key            = "env/prod/terraform.tfstate"
region         = "us-east-1"
dynamodb_table = "aws-iac-prod-tflock"
encrypt        = true
