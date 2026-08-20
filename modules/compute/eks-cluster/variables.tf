variable "name" {
  description = "Name of the EKS cluster and prefix applied to all associated resources."
  type        = string
}

variable "kubernetes_version" {
  description = "Kubernetes version of the control plane. Defaults to the latest version supported by EKS when null."
  type        = string
  default     = null
}

variable "vpc_id" {
  description = "ID of the VPC the cluster is deployed into. Required when create_security_group is true."
  type        = string
  default     = null
}

variable "subnet_ids" {
  description = "Subnet IDs for the control plane ENIs and the default subnets for node groups and Fargate profiles."
  type        = list(string)
}

variable "create_security_group" {
  description = "Whether to create an additional control plane security group for the cluster."
  type        = bool
  default     = true
}

variable "security_group_ids" {
  description = "Existing security group IDs attached to the control plane ENIs."
  type        = list(string)
  default     = []
}

variable "egress_cidr_blocks" {
  description = "CIDR blocks the module-created control plane security group may send traffic to. The control plane needs outbound access to AWS API endpoints with non-fixed IP ranges; narrow this or use VPC endpoints where feasible."
  type        = list(string)
  default     = ["0.0.0.0/0"]
}

variable "endpoint_private_access" {
  description = "Whether the Kubernetes API server endpoint is reachable from within the VPC."
  type        = bool
  default     = true
}

variable "endpoint_public_access" {
  description = "Whether the Kubernetes API server endpoint is reachable from the internet."
  type        = bool
  default     = false
}

variable "public_access_cidrs" {
  description = "CIDR blocks allowed to reach the public API server endpoint. Only applied when endpoint_public_access is true."
  type        = list(string)
  default     = []
}

variable "enabled_cluster_log_types" {
  description = "Control plane log types shipped to CloudWatch Logs. Valid values: api, audit, authenticator, controllerManager, scheduler."
  type        = list(string)
  default     = ["api", "audit", "authenticator", "controllerManager", "scheduler"]

  validation {
    condition     = alltrue([for t in var.enabled_cluster_log_types : contains(["api", "audit", "authenticator", "controllerManager", "scheduler"], t)])
    error_message = "enabled_cluster_log_types entries must be one of api, audit, authenticator, controllerManager or scheduler."
  }
}

variable "encryption_kms_key_arn" {
  description = "ARN of an existing KMS key used to envelope-encrypt Kubernetes resources. When null and create_encryption_kms_key is true, the module creates one."
  type        = string
  default     = null
}

variable "enable_secrets_encryption" {
  description = "Whether Kubernetes secrets are envelope-encrypted with KMS. Set to false only for an explicit, informed exception."
  type        = bool
  default     = true
}

variable "create_encryption_kms_key" {
  description = "Whether to create a KMS key for envelope encryption when encryption_kms_key_arn is not supplied."
  type        = bool
  default     = true
}

variable "encryption_resources" {
  description = "Kubernetes resource types covered by envelope encryption."
  type        = list(string)
  default     = ["secrets"]
}

variable "authentication_mode" {
  description = "Cluster authentication mode. Valid values: API, API_AND_CONFIG_MAP, CONFIG_MAP."
  type        = string
  default     = "API_AND_CONFIG_MAP"

  validation {
    condition     = contains(["API", "API_AND_CONFIG_MAP", "CONFIG_MAP"], var.authentication_mode)
    error_message = "authentication_mode must be one of API, API_AND_CONFIG_MAP or CONFIG_MAP."
  }
}

variable "bootstrap_cluster_creator_admin_permissions" {
  description = "Whether the IAM principal creating the cluster receives cluster admin permissions."
  type        = bool
  default     = false
}

variable "service_ipv4_cidr" {
  description = "CIDR block from which Kubernetes service cluster IPs are assigned."
  type        = string
  default     = null
}

variable "ip_family" {
  description = "IP family used to assign Kubernetes pod and service addresses. Valid values: ipv4, ipv6."
  type        = string
  default     = null

  validation {
    condition     = var.ip_family == null ? true : contains(["ipv4", "ipv6"], var.ip_family)
    error_message = "ip_family must be either ipv4 or ipv6."
  }
}

variable "create_cluster_role" {
  description = "Whether to create the cluster IAM role with the EKS cluster and VPC resource controller managed policies."
  type        = bool
  default     = true
}

variable "cluster_role_arn" {
  description = "ARN of an existing cluster IAM role. Used when create_cluster_role is false."
  type        = string
  default     = null
}

variable "cluster_role_policy_arns" {
  description = "Additional managed policy ARNs attached to the created cluster role."
  type        = list(string)
  default     = []
}

variable "create_cloudwatch_log_group" {
  description = "Whether to create the /aws/eks/<name>/cluster log group ahead of the cluster."
  type        = bool
  default     = true
}

variable "cloudwatch_log_group_retention_in_days" {
  description = "Retention period of the control plane log group in days."
  type        = number
  default     = 90
}

variable "cloudwatch_log_group_kms_key_arn" {
  description = "ARN of a KMS key used to encrypt the control plane log group."
  type        = string
  default     = null
}

variable "enable_irsa" {
  description = "Whether to create an IAM OIDC provider for the cluster so service accounts can assume IAM roles."
  type        = bool
  default     = true
}

variable "oidc_client_id_list" {
  description = "Client IDs registered with the IAM OIDC provider."
  type        = list(string)
  default     = ["sts.amazonaws.com"]
}

variable "oidc_thumbprint_list" {
  description = "Optional CA thumbprints for the IAM OIDC provider. Left empty because AWS no longer requires them for EKS issuers."
  type        = list(string)
  default     = []
}

variable "access_entries" {
  description = "Map of EKS access entries keyed by a caller-chosen name, each with the access policies associated to it."
  type = map(object({
    principal_arn     = string
    kubernetes_groups = optional(list(string))
    user_name         = optional(string)
    type              = optional(string, "STANDARD")
    policy_associations = optional(map(object({
      policy_arn        = string
      access_scope_type = optional(string, "cluster")
      namespaces        = optional(list(string))
    })), {})
  }))
  default = {}

  validation {
    condition     = alltrue([for e in var.access_entries : contains(["STANDARD", "FARGATE_LINUX", "EC2_LINUX", "EC2_WINDOWS"], e.type)])
    error_message = "access_entries type must be one of STANDARD, FARGATE_LINUX, EC2_LINUX or EC2_WINDOWS."
  }

  validation {
    condition     = alltrue(flatten([for e in var.access_entries : [for p in e.policy_associations : contains(["cluster", "namespace"], p.access_scope_type)]]))
    error_message = "access_entries policy association access_scope_type must be either cluster or namespace."
  }
}

variable "addons" {
  description = "Map of EKS managed add-ons keyed by add-on name."
  type = map(object({
    addon_name                  = optional(string)
    addon_version               = optional(string)
    resolve_conflicts_on_create = optional(string, "OVERWRITE")
    resolve_conflicts_on_update = optional(string, "OVERWRITE")
    service_account_role_arn    = optional(string)
    configuration_values        = optional(string)
    preserve                    = optional(bool, true)
  }))
  default = {}

  validation {
    condition     = alltrue([for a in var.addons : contains(["NONE", "OVERWRITE"], a.resolve_conflicts_on_create)])
    error_message = "addons resolve_conflicts_on_create must be either NONE or OVERWRITE."
  }

  validation {
    condition     = alltrue([for a in var.addons : contains(["NONE", "OVERWRITE", "PRESERVE"], a.resolve_conflicts_on_update)])
    error_message = "addons resolve_conflicts_on_update must be one of NONE, OVERWRITE or PRESERVE."
  }
}

variable "create_node_role" {
  description = "Whether to create a shared node IAM role used by node groups that do not supply their own."
  type        = bool
  default     = true
}

variable "node_role_policy_arns" {
  description = "Additional managed policy ARNs attached to the created node role."
  type        = list(string)
  default     = []
}

variable "node_groups" {
  description = "Map of EKS managed node groups keyed by a caller-chosen suffix."
  type = map(object({
    name                 = optional(string)
    node_role_arn        = optional(string)
    subnet_ids           = optional(list(string))
    kubernetes_version   = optional(string)
    release_version      = optional(string)
    min_size             = optional(number, 1)
    max_size             = optional(number, 3)
    desired_size         = optional(number, 1)
    instance_types       = optional(list(string))
    capacity_type        = optional(string, "ON_DEMAND")
    ami_type             = optional(string)
    disk_size            = optional(number)
    force_update_version = optional(bool)
    labels               = optional(map(string), {})
    launch_template = optional(object({
      id      = optional(string)
      name    = optional(string)
      version = string
    }))
    taints = optional(list(object({
      key    = string
      value  = optional(string)
      effect = string
    })), [])
    max_unavailable            = optional(number)
    max_unavailable_percentage = optional(number)
    remote_access = optional(object({
      ec2_ssh_key               = string
      source_security_group_ids = optional(list(string))
    }))
    tags = optional(map(string), {})
  }))
  default = {}

  validation {
    condition     = alltrue([for g in var.node_groups : contains(["ON_DEMAND", "SPOT"], g.capacity_type)])
    error_message = "node_groups capacity_type must be either ON_DEMAND or SPOT."
  }

  validation {
    condition     = alltrue(flatten([for g in var.node_groups : [for t in g.taints : contains(["NO_SCHEDULE", "NO_EXECUTE", "PREFER_NO_SCHEDULE"], t.effect)]]))
    error_message = "node_groups taint effect must be one of NO_SCHEDULE, NO_EXECUTE or PREFER_NO_SCHEDULE."
  }
}

variable "create_fargate_pod_execution_role" {
  description = "Whether to create a Fargate pod execution role shared by the Fargate profiles."
  type        = bool
  default     = false
}

variable "fargate_pod_execution_role_arn" {
  description = "ARN of an existing Fargate pod execution role. Used when create_fargate_pod_execution_role is false."
  type        = string
  default     = null
}

variable "fargate_profiles" {
  description = "Map of EKS Fargate profiles keyed by a caller-chosen suffix."
  type = map(object({
    name                   = optional(string)
    pod_execution_role_arn = optional(string)
    subnet_ids             = optional(list(string))
    selectors = list(object({
      namespace = string
      labels    = optional(map(string))
    }))
  }))
  default = {}
}

variable "tags" {
  description = "Tags applied to every resource created by this module."
  type        = map(string)
  default     = {}
}
