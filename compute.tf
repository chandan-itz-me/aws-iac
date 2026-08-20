# -----------------------------------------------------------------------------
# Compute resources
# Configure each map in variables.tf to enable the corresponding module.
# -----------------------------------------------------------------------------

module "autoscaling_groups" {
  for_each = var.autoscaling_groups
  source   = "./modules/compute/asg"

  name                      = try(each.value.name, "${var.project_name}-${each.key}")
  ami                       = try(each.value.ami, null)
  subnet_ids                = try(each.value.subnet_ids, module.subnets.private_subnet_ids)
  iam_instance_profile_name = module.asg_instance_roles[each.key].instance_profile_name
  tags                      = local.common_tags
}

module "ec2_instances" {
  for_each = var.ec2_instances
  source   = "./modules/compute/ec2-instance"

  name                 = try(each.value.name, "${var.project_name}-${each.key}")
  iam_instance_profile = module.ec2_instance_roles[each.key].instance_profile_name
  tags                 = local.common_tags
}

module "ecs_clusters" {
  for_each = var.ecs_clusters
  source   = "./modules/compute/ecs-cluster"

  name = try(each.value.name, "${var.project_name}-${each.key}")
  tags = local.common_tags
}

module "ecs_services" {
  for_each = var.ecs_services
  source   = "./modules/compute/ecs-service"

  name                  = try(each.value.name, "${var.project_name}-${each.key}")
  cluster_arn           = try(each.value.cluster_arn, null)
  cluster_name          = try(each.value.cluster_name, null)
  container_definitions = try(each.value.container_definitions, {})
  create_execution_role = false
  execution_role_arn    = module.ecs_execution_roles[each.key].role_arn
  create_task_role      = false
  task_role_arn         = module.ecs_task_roles[each.key].role_arn
  tags                  = local.common_tags
}

module "eks_clusters" {
  for_each = var.eks_clusters
  source   = "./modules/compute/eks-cluster"

  name       = try(each.value.name, "${var.project_name}-${each.key}")
  subnet_ids = try(each.value.subnet_ids, module.subnets.private_subnet_ids)
  tags       = local.common_tags
}
