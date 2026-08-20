data "aws_partition" "current" {}

locals {
  cluster_role_arn = var.create_cluster_role ? aws_iam_role.cluster[0].arn : var.cluster_role_arn
  node_role_arn    = var.create_node_role ? aws_iam_role.node[0].arn : null

  fargate_role_arn = var.create_fargate_pod_execution_role ? aws_iam_role.fargate[0].arn : var.fargate_pod_execution_role_arn

  create_encryption_kms_key = var.enable_secrets_encryption && var.encryption_kms_key_arn == null && var.create_encryption_kms_key
  encryption_kms_key_arn    = var.enable_secrets_encryption ? coalesce(var.encryption_kms_key_arn, try(aws_kms_key.encryption[0].arn, null)) : null

  security_group_ids = concat(
    var.create_security_group ? [aws_security_group.this[0].id] : [],
    var.security_group_ids,
  )

  cluster_role_policy_arns = [
    "arn:${data.aws_partition.current.partition}:iam::aws:policy/AmazonEKSClusterPolicy",
    "arn:${data.aws_partition.current.partition}:iam::aws:policy/AmazonEKSVPCResourceController",
  ]

  node_role_policy_arns = [
    "arn:${data.aws_partition.current.partition}:iam::aws:policy/AmazonEKSWorkerNodePolicy",
    "arn:${data.aws_partition.current.partition}:iam::aws:policy/AmazonEKS_CNI_Policy",
    "arn:${data.aws_partition.current.partition}:iam::aws:policy/AmazonEC2ContainerRegistryReadOnly",
    "arn:${data.aws_partition.current.partition}:iam::aws:policy/AmazonSSMManagedInstanceCore",
  ]

  access_policy_associations = merge([
    for entry_key, entry in var.access_entries : {
      for policy_key, policy in entry.policy_associations :
      "${entry_key}/${policy_key}" => {
        entry_key         = entry_key
        principal_arn     = entry.principal_arn
        policy_arn        = policy.policy_arn
        access_scope_type = policy.access_scope_type
        namespaces        = policy.namespaces
      }
    }
  ]...)
}

resource "aws_iam_role" "cluster" {
  count = var.create_cluster_role ? 1 : 0

  name = "${var.name}-cluster"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Action    = "sts:AssumeRole"
      Principal = { Service = "eks.amazonaws.com" }
    }]
  })

  tags = merge(var.tags, { Name = "${var.name}-cluster" })
}

resource "aws_iam_role_policy_attachment" "cluster" {
  for_each = var.create_cluster_role ? toset(concat(local.cluster_role_policy_arns, var.cluster_role_policy_arns)) : toset([])

  role       = aws_iam_role.cluster[0].name
  policy_arn = each.value
}

resource "aws_security_group" "this" {
  count = var.create_security_group ? 1 : 0

  name        = "${var.name}-cluster"
  description = "Control plane security group for EKS cluster ${var.name}."
  vpc_id      = var.vpc_id

  tags = merge(var.tags, { Name = "${var.name}-cluster" })
}

resource "aws_security_group_rule" "egress" {
  count = var.create_security_group ? 1 : 0

  # trivy:ignore:AWS-0104 -- the control plane must reach AWS API endpoints (ECR, S3, STS, EC2) whose
  # IP ranges are not fixed; restrict via egress_cidr_blocks or VPC endpoints where feasible.
  type              = "egress"
  security_group_id = aws_security_group.this[0].id
  description       = "Outbound traffic from the control plane."
  from_port         = 0
  to_port           = 0
  protocol          = "-1"
  cidr_blocks       = var.egress_cidr_blocks
}

resource "aws_kms_key" "encryption" {
  count = local.create_encryption_kms_key ? 1 : 0

  description             = "Envelope encryption key for EKS cluster ${var.name} secrets."
  enable_key_rotation     = true
  deletion_window_in_days = 30

  tags = merge(var.tags, { Name = "${var.name}-eks-secrets" })
}

resource "aws_kms_alias" "encryption" {
  count = local.create_encryption_kms_key ? 1 : 0

  name          = "alias/${var.name}-eks-secrets"
  target_key_id = aws_kms_key.encryption[0].key_id
}

resource "aws_cloudwatch_log_group" "this" {
  count = var.create_cloudwatch_log_group ? 1 : 0

  name              = "/aws/eks/${var.name}/cluster"
  retention_in_days = var.cloudwatch_log_group_retention_in_days
  kms_key_id        = var.cloudwatch_log_group_kms_key_arn

  tags = merge(var.tags, { Name = "/aws/eks/${var.name}/cluster" })
}

resource "aws_eks_cluster" "this" {
  name                      = var.name
  role_arn                  = local.cluster_role_arn
  version                   = var.kubernetes_version
  enabled_cluster_log_types = var.enabled_cluster_log_types

  vpc_config {
    subnet_ids              = var.subnet_ids
    security_group_ids      = local.security_group_ids
    endpoint_private_access = var.endpoint_private_access
    endpoint_public_access  = var.endpoint_public_access
    public_access_cidrs     = var.endpoint_public_access ? var.public_access_cidrs : null
  }

  access_config {
    authentication_mode                         = var.authentication_mode
    bootstrap_cluster_creator_admin_permissions = var.bootstrap_cluster_creator_admin_permissions
  }

  dynamic "encryption_config" {
    for_each = local.encryption_kms_key_arn != null ? [1] : []

    content {
      provider {
        key_arn = local.encryption_kms_key_arn
      }
      resources = var.encryption_resources
    }
  }

  dynamic "kubernetes_network_config" {
    for_each = var.service_ipv4_cidr != null || var.ip_family != null ? [1] : []

    content {
      service_ipv4_cidr = var.service_ipv4_cidr
      ip_family         = var.ip_family
    }
  }

  tags = merge(var.tags, { Name = var.name })

  depends_on = [
    aws_iam_role_policy_attachment.cluster,
    aws_cloudwatch_log_group.this,
  ]
}

resource "aws_eks_access_entry" "this" {
  for_each = var.access_entries

  cluster_name      = aws_eks_cluster.this.name
  principal_arn     = each.value.principal_arn
  kubernetes_groups = each.value.kubernetes_groups
  user_name         = each.value.user_name
  type              = each.value.type

  tags = merge(var.tags, { Name = "${var.name}-${each.key}" })
}

resource "aws_eks_access_policy_association" "this" {
  for_each = local.access_policy_associations

  cluster_name  = aws_eks_cluster.this.name
  principal_arn = each.value.principal_arn
  policy_arn    = each.value.policy_arn

  access_scope {
    type       = each.value.access_scope_type
    namespaces = each.value.access_scope_type == "namespace" ? each.value.namespaces : null
  }

  depends_on = [aws_eks_access_entry.this]
}

resource "aws_iam_openid_connect_provider" "this" {
  count = var.enable_irsa ? 1 : 0

  url             = aws_eks_cluster.this.identity[0].oidc[0].issuer
  client_id_list  = var.oidc_client_id_list
  thumbprint_list = length(var.oidc_thumbprint_list) > 0 ? var.oidc_thumbprint_list : null

  tags = merge(var.tags, { Name = "${var.name}-oidc" })
}

resource "aws_eks_addon" "this" {
  for_each = var.addons

  cluster_name                = aws_eks_cluster.this.name
  addon_name                  = coalesce(each.value.addon_name, each.key)
  addon_version               = each.value.addon_version
  resolve_conflicts_on_create = each.value.resolve_conflicts_on_create
  resolve_conflicts_on_update = each.value.resolve_conflicts_on_update
  service_account_role_arn    = each.value.service_account_role_arn
  configuration_values        = each.value.configuration_values
  preserve                    = each.value.preserve

  tags = merge(var.tags, { Name = "${var.name}-${each.key}" })

  depends_on = [aws_eks_node_group.this]
}

resource "aws_iam_role" "node" {
  count = var.create_node_role ? 1 : 0

  name = "${var.name}-node"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Action    = "sts:AssumeRole"
      Principal = { Service = "ec2.amazonaws.com" }
    }]
  })

  tags = merge(var.tags, { Name = "${var.name}-node" })
}

resource "aws_iam_role_policy_attachment" "node" {
  for_each = var.create_node_role ? toset(concat(local.node_role_policy_arns, var.node_role_policy_arns)) : toset([])

  role       = aws_iam_role.node[0].name
  policy_arn = each.value
}

resource "aws_eks_node_group" "this" {
  for_each = var.node_groups

  cluster_name         = aws_eks_cluster.this.name
  node_group_name      = coalesce(each.value.name, "${var.name}-${each.key}")
  node_role_arn        = coalesce(each.value.node_role_arn, local.node_role_arn)
  subnet_ids           = each.value.subnet_ids != null ? each.value.subnet_ids : var.subnet_ids
  version              = each.value.kubernetes_version
  release_version      = each.value.release_version
  capacity_type        = each.value.capacity_type
  ami_type             = each.value.ami_type
  labels               = each.value.labels
  force_update_version = each.value.force_update_version

  # Both attributes must be unset when the instance profile comes from a launch template.
  instance_types = each.value.launch_template != null ? null : each.value.instance_types
  disk_size      = each.value.launch_template != null ? null : each.value.disk_size

  scaling_config {
    min_size     = each.value.min_size
    max_size     = each.value.max_size
    desired_size = each.value.desired_size
  }

  dynamic "launch_template" {
    for_each = each.value.launch_template != null ? [each.value.launch_template] : []

    content {
      id      = launch_template.value.id
      name    = launch_template.value.name
      version = launch_template.value.version
    }
  }

  dynamic "taint" {
    for_each = each.value.taints

    content {
      key    = taint.value.key
      value  = taint.value.value
      effect = taint.value.effect
    }
  }

  dynamic "update_config" {
    for_each = each.value.max_unavailable != null || each.value.max_unavailable_percentage != null ? [1] : []

    content {
      max_unavailable            = each.value.max_unavailable
      max_unavailable_percentage = each.value.max_unavailable_percentage
    }
  }

  dynamic "remote_access" {
    for_each = each.value.remote_access != null ? [each.value.remote_access] : []

    content {
      ec2_ssh_key               = remote_access.value.ec2_ssh_key
      source_security_group_ids = remote_access.value.source_security_group_ids
    }
  }

  tags = merge(var.tags, each.value.tags, { Name = coalesce(each.value.name, "${var.name}-${each.key}") })

  lifecycle {
    ignore_changes = [scaling_config[0].desired_size]
  }

  depends_on = [aws_iam_role_policy_attachment.node]
}

resource "aws_iam_role" "fargate" {
  count = var.create_fargate_pod_execution_role ? 1 : 0

  name = "${var.name}-fargate"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Action    = "sts:AssumeRole"
      Principal = { Service = "eks-fargate-pods.amazonaws.com" }
    }]
  })

  tags = merge(var.tags, { Name = "${var.name}-fargate" })
}

resource "aws_iam_role_policy_attachment" "fargate" {
  count = var.create_fargate_pod_execution_role ? 1 : 0

  role       = aws_iam_role.fargate[0].name
  policy_arn = "arn:${data.aws_partition.current.partition}:iam::aws:policy/AmazonEKSFargatePodExecutionRolePolicy"
}

resource "aws_eks_fargate_profile" "this" {
  for_each = var.fargate_profiles

  cluster_name           = aws_eks_cluster.this.name
  fargate_profile_name   = coalesce(each.value.name, "${var.name}-${each.key}")
  pod_execution_role_arn = coalesce(each.value.pod_execution_role_arn, local.fargate_role_arn)
  subnet_ids             = each.value.subnet_ids != null ? each.value.subnet_ids : var.subnet_ids

  dynamic "selector" {
    for_each = each.value.selectors

    content {
      namespace = selector.value.namespace
      labels    = selector.value.labels
    }
  }

  tags = merge(var.tags, { Name = coalesce(each.value.name, "${var.name}-${each.key}") })

  depends_on = [aws_iam_role_policy_attachment.fargate]
}
