# -----------------------------------------------------------------------------
# Global settings
# -----------------------------------------------------------------------------

variable "aws_region" {
  description = "AWS region where the root composition is deployed."
  type        = string
}

variable "project_name" {
  description = "Project name used as the resource naming prefix."
  type        = string
}

variable "environment" {
  description = "Deployment environment, such as dev, staging, or prod."
  type        = string
}

variable "common_tags" {
  description = "Tags applied to all resources through the AWS provider."
  type        = map(string)
  default     = {}
}

# -----------------------------------------------------------------------------
# Networking
# -----------------------------------------------------------------------------

variable "vpc_cidr" {
  description = "Primary IPv4 CIDR block for the VPC."
  type        = string
}

variable "public_subnets" {
  description = "Public subnet definitions keyed by stable subnet name."
  type = map(object({
    cidr_block        = string
    availability_zone = string
    ipv6_cidr_block   = optional(string)
    tags              = optional(map(string), {})
  }))
  default = {}
}

variable "private_subnets" {
  description = "Private subnet definitions keyed by stable subnet name."
  type = map(object({
    cidr_block        = string
    availability_zone = string
    ipv6_cidr_block   = optional(string)
    tags              = optional(map(string), {})
  }))
  default = {}
}

variable "database_subnets" {
  description = "Database subnet definitions keyed by stable subnet name."
  type = map(object({
    cidr_block        = string
    availability_zone = string
    ipv6_cidr_block   = optional(string)
    tags              = optional(map(string), {})
  }))
  default = {}
}

variable "nat_gateway_ids" {
  description = "Existing NAT gateway IDs keyed by availability zone for private routes."
  type        = map(string)
  default     = {}
}

# -----------------------------------------------------------------------------
# Object storage
# -----------------------------------------------------------------------------

variable "artifact_bucket_name" {
  description = "Globally unique S3 bucket name used for application artifacts."
  type        = string
}

# -----------------------------------------------------------------------------
# Lambda
# -----------------------------------------------------------------------------

variable "lambda_name" {
  description = "Lambda function name."
  type        = string
}

variable "lambda_filename" {
  description = "Path to the Lambda deployment ZIP relative to this root module."
  type        = string
}

variable "lambda_source_code_hash" {
  description = "Base64-encoded SHA256 hash of the Lambda deployment ZIP."
  type        = string
}

variable "lambda_runtime" {
  description = "Lambda managed runtime identifier."
  type        = string
  default     = "nodejs20.x"
}

variable "lambda_handler" {
  description = "Lambda handler entry point."
  type        = string
  default     = "index.handler"
}

variable "lambda_environment_variables" {
  description = "Environment variables passed to the Lambda function."
  type        = map(string)
  default     = {}
  sensitive   = true
}

# -----------------------------------------------------------------------------
# Optional compute module configurations
# -----------------------------------------------------------------------------

variable "autoscaling_groups" {
  description = "Auto Scaling Group configurations keyed by logical name. Values are passed to the ASG module."
  type        = map(any)
  default     = {}
}

variable "ec2_instances" {
  description = "EC2 instance configurations keyed by logical name. Values are passed to the EC2 module."
  type        = map(any)
  default     = {}
}

variable "ecs_clusters" {
  description = "ECS cluster configurations keyed by logical name. Values are passed to the ECS cluster module."
  type        = map(any)
  default     = {}
}

variable "ecs_services" {
  description = "ECS service configurations keyed by logical name. Values are passed to the ECS service module."
  type        = map(any)
  default     = {}
}

variable "eks_clusters" {
  description = "EKS cluster configurations keyed by logical name. Values are passed to the EKS module."
  type        = map(any)
  default     = {}
}

# -----------------------------------------------------------------------------
# Optional database module configurations
# -----------------------------------------------------------------------------

variable "dynamodb_tables" {
  description = "DynamoDB table configurations keyed by logical name. Values are passed to the DynamoDB module."
  type        = map(any)
  default     = {}
}

variable "rds_databases" {
  description = "RDS or Aurora configurations keyed by logical name. Values are passed to the RDS module."
  type        = map(any)
  default     = {}
}

variable "elasticache_clusters" {
  description = "ElastiCache configurations keyed by logical name. Values are passed to the ElastiCache module."
  type        = map(any)
  default     = {}
}

# -----------------------------------------------------------------------------
# Optional messaging module configurations
# -----------------------------------------------------------------------------

variable "sns_topics" {
  description = "SNS topic configurations keyed by logical name. Values are passed to the SNS module."
  type        = map(any)
  default     = {}
}

variable "sqs_queues" {
  description = "SQS queue configurations keyed by logical name. Values are passed to the SQS module."
  type        = map(any)
  default     = {}
}

variable "eventbridge_buses" {
  description = "EventBridge configurations keyed by logical name. Values are passed to the EventBridge module."
  type        = map(any)
  default     = {}
}

# -----------------------------------------------------------------------------
# Optional networking module configurations
# -----------------------------------------------------------------------------

variable "route53_zones" {
  description = "Route 53 hosted zone configurations keyed by logical name. Values are passed to the Route 53 module."
  type        = map(any)
  default     = {}
}

variable "security_groups" {
  description = "Security group configurations keyed by logical name. Values are passed to the security group module."
  type        = map(any)
  default     = {}
}

variable "vpc_endpoints" {
  description = "VPC endpoint configurations keyed by logical name. Values are passed to the endpoint module."
  type        = map(any)
  default     = {}
}

variable "vpc_peerings" {
  description = "VPC peering configurations keyed by logical name. Values are passed to the peering module."
  type        = map(any)
  default     = {}
}

# -----------------------------------------------------------------------------
# Optional edge module configurations
# -----------------------------------------------------------------------------

variable "load_balancers" {
  description = "ALB or NLB configurations keyed by logical name. Values are passed to the load balancer module."
  type        = map(any)
  default     = {}
}

variable "cloudfront_distributions" {
  description = "CloudFront distribution configurations keyed by logical name. Values are passed to the CloudFront module."
  type        = map(any)
  default     = {}
}

variable "api_gateways" {
  description = "API Gateway configurations keyed by logical name. Values are passed to the API Gateway module."
  type        = map(any)
  default     = {}
}

# -----------------------------------------------------------------------------
# Optional security module configurations
# -----------------------------------------------------------------------------

variable "iam_roles" {
  description = "IAM role configurations keyed by logical name. Values are passed to the IAM role module."
  type        = map(any)
  default     = {}
}

variable "iam_policies" {
  description = "IAM policy configurations keyed by logical name. Values are passed to the IAM policy module."
  type        = map(any)
  default     = {}
}

variable "kms_keys" {
  description = "KMS key configurations keyed by logical name. Values are passed to the KMS module."
  type        = map(any)
  default     = {}
}

variable "acm_certificates" {
  description = "ACM certificate configurations keyed by logical name. Values are passed to the ACM module."
  type        = map(any)
  default     = {}
}

variable "secrets" {
  description = "Secrets Manager configurations keyed by logical name. Values are passed to the secrets module."
  type        = map(any)
  default     = {}
}

# -----------------------------------------------------------------------------
# Optional observability, state, and file storage configurations
# -----------------------------------------------------------------------------

variable "cloudtrail_trails" {
  description = "CloudTrail configurations keyed by logical name. Values are passed to the CloudTrail module."
  type        = map(any)
  default     = {}
}

variable "cloudwatch_alarms" {
  description = "CloudWatch alarm configurations keyed by logical name. Values are passed to the alarms module."
  type        = map(any)
  default     = {}
}

variable "state_backends" {
  description = "Remote state bootstrap configurations keyed by logical name. Values are passed to the state backend module."
  type        = map(any)
  default     = {}
}

variable "efs_filesystems" {
  description = "EFS configurations keyed by logical name. Values are passed to the EFS module."
  type        = map(any)
  default     = {}
}
