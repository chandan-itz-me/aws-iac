variable "name" {
  description = "Name prefix applied to the VPC and all associated resources."
  type        = string
}

variable "cidr_block" {
  description = "Primary IPv4 CIDR block for the VPC."
  type        = string
}

variable "secondary_cidr_blocks" {
  description = "Additional IPv4 CIDR blocks to associate with the VPC."
  type        = list(string)
  default     = []
}

variable "instance_tenancy" {
  description = "Tenancy of instances launched into the VPC. Valid values: default, dedicated."
  type        = string
  default     = "default"

  validation {
    condition     = contains(["default", "dedicated"], var.instance_tenancy)
    error_message = "instance_tenancy must be either 'default' or 'dedicated'."
  }
}

variable "enable_dns_support" {
  description = "Whether DNS resolution is supported in the VPC."
  type        = bool
  default     = true
}

variable "enable_dns_hostnames" {
  description = "Whether instances receive public DNS hostnames."
  type        = bool
  default     = true
}

variable "assign_generated_ipv6_cidr_block" {
  description = "Whether to request an Amazon-provided /56 IPv6 CIDR block for the VPC."
  type        = bool
  default     = false
}

variable "create_internet_gateway" {
  description = "Whether to create and attach an internet gateway to the VPC."
  type        = bool
  default     = true
}

variable "enable_default_security_group_lockdown" {
  description = "Whether to strip all ingress and egress rules from the VPC default security group."
  type        = bool
  default     = true
}

variable "enable_flow_logs" {
  description = "Whether to enable VPC flow logs."
  type        = bool
  default     = false
}

variable "flow_logs_destination_type" {
  description = "Destination for VPC flow logs. Valid values: cloud-watch-logs, s3."
  type        = string
  default     = "cloud-watch-logs"

  validation {
    condition     = contains(["cloud-watch-logs", "s3"], var.flow_logs_destination_type)
    error_message = "flow_logs_destination_type must be 'cloud-watch-logs' or 's3'."
  }
}

variable "flow_logs_destination_arn" {
  description = "ARN of an existing S3 bucket or CloudWatch log group to send flow logs to. Required when enable_flow_logs is true."
  type        = string
  default     = null
}

variable "flow_logs_iam_role_arn" {
  description = "IAM role ARN used to publish flow logs to CloudWatch Logs. Required when destination type is cloud-watch-logs."
  type        = string
  default     = null
}

variable "flow_logs_traffic_type" {
  description = "Type of traffic captured by flow logs. Valid values: ACCEPT, REJECT, ALL."
  type        = string
  default     = "ALL"

  validation {
    condition     = contains(["ACCEPT", "REJECT", "ALL"], var.flow_logs_traffic_type)
    error_message = "flow_logs_traffic_type must be one of ACCEPT, REJECT or ALL."
  }
}

variable "tags" {
  description = "Tags applied to every resource created by this module."
  type        = map(string)
  default     = {}
}
