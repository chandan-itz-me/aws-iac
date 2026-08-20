# -----------------------------------------------------------------------------
# Lambda function
# -----------------------------------------------------------------------------

module "lambda" {
  source = "./modules/compute/lambda"

  name                  = var.lambda_name
  filename              = var.lambda_filename
  source_code_hash      = var.lambda_source_code_hash
  runtime               = var.lambda_runtime
  handler               = var.lambda_handler
  publish               = true
  create_role           = false
  role_arn              = module.lambda_execution_role.role_arn
  create_log_group      = true
  tracing_mode          = "Active"
  environment_variables = var.lambda_environment_variables
  tags                  = local.common_tags
}
