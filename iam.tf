# -----------------------------------------------------------------------------
# IAM policy ARN helpers
# -----------------------------------------------------------------------------

data "aws_partition" "current" {}

locals {
  aws_managed_policy = "arn:${data.aws_partition.current.partition}:iam::aws:policy"
}

# -----------------------------------------------------------------------------
# Lambda execution role
# -----------------------------------------------------------------------------

module "lambda_execution_role" {
  source = "./modules/security/iam-role"

  name                       = "${var.project_name}-${var.environment}-lambda"
  trusted_service_principals = ["lambda.amazonaws.com"]
  managed_policy_arns = [
    "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole",
  ]
  tags = local.common_tags
}

# -----------------------------------------------------------------------------
# EC2 and Auto Scaling instance roles
# -----------------------------------------------------------------------------

module "ec2_instance_roles" {
  for_each = var.ec2_instances
  source   = "./modules/security/iam-role"

  name                       = "${var.project_name}-${var.environment}-${each.key}-ec2"
  trusted_service_principals = ["ec2.amazonaws.com"]
  create_instance_profile    = true
  managed_policy_arns = [
    "${local.aws_managed_policy}/AmazonSSMManagedInstanceCore",
    "${local.aws_managed_policy}/CloudWatchAgentServerPolicy",
  ]
  tags = local.common_tags
}

module "asg_instance_roles" {
  for_each = var.autoscaling_groups
  source   = "./modules/security/iam-role"

  name                       = "${var.project_name}-${var.environment}-${each.key}-asg"
  trusted_service_principals = ["ec2.amazonaws.com"]
  create_instance_profile    = true
  managed_policy_arns = [
    "${local.aws_managed_policy}/AmazonSSMManagedInstanceCore",
    "${local.aws_managed_policy}/CloudWatchAgentServerPolicy",
  ]
  tags = local.common_tags
}

# -----------------------------------------------------------------------------
# ECS task execution and application roles
# -----------------------------------------------------------------------------

module "ecs_execution_roles" {
  for_each = var.ecs_services
  source   = "./modules/security/iam-role"

  name                       = "${var.project_name}-${var.environment}-${each.key}-ecs-execution"
  trusted_service_principals = ["ecs-tasks.amazonaws.com"]
  managed_policy_arns = concat(
    ["${local.aws_managed_policy}/service-role/AmazonECSTaskExecutionRolePolicy"],
    try(each.value.execution_role_policy_arns, []),
  )
  tags = local.common_tags
}

module "ecs_task_roles" {
  for_each = var.ecs_services
  source   = "./modules/security/iam-role"

  name                       = "${var.project_name}-${var.environment}-${each.key}-ecs-task"
  trusted_service_principals = ["ecs-tasks.amazonaws.com"]
  managed_policy_arns        = try(each.value.task_role_policy_arns, [])
  inline_policies = try(each.value.task_role_inline_policy_json, null) != null ? {
    application = each.value.task_role_inline_policy_json
  } : {}
  tags = local.common_tags
}
