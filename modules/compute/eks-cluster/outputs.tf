output "cluster_id" {
  description = "ID of the EKS cluster."
  value       = aws_eks_cluster.this.id
}

output "cluster_name" {
  description = "Name of the EKS cluster."
  value       = aws_eks_cluster.this.name
}

output "cluster_arn" {
  description = "ARN of the EKS cluster."
  value       = aws_eks_cluster.this.arn
}

output "cluster_endpoint" {
  description = "Endpoint of the Kubernetes API server."
  value       = aws_eks_cluster.this.endpoint
}

output "cluster_version" {
  description = "Kubernetes version running on the control plane."
  value       = aws_eks_cluster.this.version
}

output "cluster_status" {
  description = "Status of the EKS cluster."
  value       = aws_eks_cluster.this.status
}

output "encryption_kms_key_arn" {
  description = "ARN of the KMS key used for secrets envelope encryption, whether supplied or module-created."
  value       = local.encryption_kms_key_arn
}

output "certificate_authority_data" {
  description = "Base64 encoded certificate data required to communicate with the cluster."
  value       = try(aws_eks_cluster.this.certificate_authority[0].data, null)
}

output "cluster_security_group_id" {
  description = "ID of the security group EKS creates and manages for the cluster."
  value       = aws_eks_cluster.this.vpc_config[0].cluster_security_group_id
}

output "security_group_id" {
  description = "ID of the control plane security group created by this module, if any."
  value       = try(aws_security_group.this[0].id, null)
}

output "oidc_issuer_url" {
  description = "OIDC issuer URL of the cluster."
  value       = try(aws_eks_cluster.this.identity[0].oidc[0].issuer, null)
}

output "oidc_provider_arn" {
  description = "ARN of the IAM OIDC provider, if created."
  value       = try(aws_iam_openid_connect_provider.this[0].arn, null)
}

output "cluster_role_arn" {
  description = "ARN of the IAM role used by the control plane."
  value       = local.cluster_role_arn
}

output "log_group_name" {
  description = "Name of the control plane CloudWatch log group, if created."
  value       = try(aws_cloudwatch_log_group.this[0].name, null)
}

output "node_group_ids" {
  description = "Map of node group keys to node group ids."
  value       = { for k, g in aws_eks_node_group.this : k => g.id }
}

output "node_group_arns" {
  description = "Map of node group keys to node group ARNs."
  value       = { for k, g in aws_eks_node_group.this : k => g.arn }
}

output "node_group_statuses" {
  description = "Map of node group keys to node group statuses."
  value       = { for k, g in aws_eks_node_group.this : k => g.status }
}

output "node_role_arns" {
  description = "Map of node group keys to the IAM role ARN each node group runs with."
  value       = { for k, g in aws_eks_node_group.this : k => g.node_role_arn }
}

output "addon_versions" {
  description = "Map of add-on keys to the resolved add-on versions."
  value       = { for k, a in aws_eks_addon.this : k => a.addon_version }
}

output "fargate_profile_arns" {
  description = "Map of Fargate profile keys to profile ARNs."
  value       = { for k, p in aws_eks_fargate_profile.this : k => p.arn }
}

output "fargate_pod_execution_role_arn" {
  description = "ARN of the Fargate pod execution role in use, if any."
  value       = local.fargate_role_arn
}

output "access_entry_arns" {
  description = "Map of access entry keys to access entry ARNs."
  value       = { for k, e in aws_eks_access_entry.this : k => e.access_entry_arn }
}
