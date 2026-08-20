# -----------------------------------------------------------------------------
# Messaging resources
# -----------------------------------------------------------------------------

module "sns_topics" {
  for_each = var.sns_topics
  source   = "./modules/messaging/sns"

  name = try(each.value.name, "${var.project_name}-${each.key}")
  tags = local.common_tags
}

module "sqs_queues" {
  for_each = var.sqs_queues
  source   = "./modules/messaging/sqs"

  name = try(each.value.name, "${var.project_name}-${each.key}")
  tags = local.common_tags
}

module "eventbridge_buses" {
  for_each = var.eventbridge_buses
  source   = "./modules/messaging/eventbridge"

  name = try(each.value.name, "${var.project_name}-${each.key}")
  tags = local.common_tags
}
