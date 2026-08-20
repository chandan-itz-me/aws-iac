data "aws_ssm_parameter" "ami" {
  count = var.ami == null && var.ami_ssm_parameter != null ? 1 : 0

  name = var.ami_ssm_parameter
}

locals {
  ami_id = var.ami != null ? var.ami : one(data.aws_ssm_parameter.ami[*].value)

  instances = {
    for i in range(var.instance_count) : format("%s-%d", var.name, i + 1) => {
      subnet_id = length(var.subnet_ids) > 0 ? element(var.subnet_ids, i) : null
    }
  }

  # Cross product of every instance with every additional volume definition.
  additional_volumes = merge([
    for instance_key, instance in local.instances : {
      for volume_key, volume in var.additional_ebs_volumes :
      "${instance_key}:${volume_key}" => merge(volume, { instance_key = instance_key })
    }
  ]...)
}

resource "aws_iam_instance_profile" "this" {
  count = var.create_iam_instance_profile ? 1 : 0

  name = "${var.name}-instance-profile"
  role = var.iam_role_name

  tags = merge(var.tags, { Name = "${var.name}-instance-profile" })
}

resource "aws_instance" "this" {
  for_each = local.instances

  ami                         = local.ami_id
  instance_type               = var.instance_type
  subnet_id                   = each.value.subnet_id
  vpc_security_group_ids      = var.vpc_security_group_ids
  key_name                    = var.key_name
  associate_public_ip_address = var.associate_public_ip_address
  private_ip                  = var.private_ip
  source_dest_check           = var.source_dest_check
  placement_group             = var.placement_group
  availability_zone           = var.availability_zone
  monitoring                  = var.monitoring
  ebs_optimized               = var.ebs_optimized
  disable_api_termination     = var.disable_api_termination
  disable_api_stop            = var.disable_api_stop
  hibernation                 = var.hibernation
  tenancy                     = var.tenancy

  iam_instance_profile = var.create_iam_instance_profile ? aws_iam_instance_profile.this[0].name : var.iam_instance_profile

  user_data                   = var.user_data
  user_data_base64            = var.user_data_base64
  user_data_replace_on_change = var.user_data_replace_on_change

  root_block_device {
    volume_size           = var.root_block_device.volume_size
    volume_type           = var.root_block_device.volume_type
    iops                  = var.root_block_device.iops
    throughput            = var.root_block_device.throughput
    encrypted             = var.root_block_device.encrypted
    kms_key_id            = var.root_block_device.kms_key_id
    delete_on_termination = var.root_block_device.delete_on_termination
    tags                  = merge(var.tags, var.root_block_device.tags, { Name = "${each.key}-root" })
  }

  dynamic "ebs_block_device" {
    for_each = var.ebs_block_devices

    content {
      device_name           = ebs_block_device.value.device_name
      volume_size           = ebs_block_device.value.volume_size
      volume_type           = ebs_block_device.value.volume_type
      iops                  = ebs_block_device.value.iops
      throughput            = ebs_block_device.value.throughput
      encrypted             = ebs_block_device.value.encrypted
      kms_key_id            = ebs_block_device.value.kms_key_id
      snapshot_id           = ebs_block_device.value.snapshot_id
      delete_on_termination = ebs_block_device.value.delete_on_termination
      tags                  = merge(var.tags, ebs_block_device.value.tags, { Name = "${each.key}-${ebs_block_device.key}" })
    }
  }

  metadata_options {
    http_endpoint               = var.metadata_options.http_endpoint
    http_tokens                 = var.metadata_options.http_tokens
    http_put_response_hop_limit = var.metadata_options.http_put_response_hop_limit
    instance_metadata_tags      = var.metadata_options.instance_metadata_tags
  }

  dynamic "credit_specification" {
    for_each = var.cpu_credits != null ? [1] : []

    content {
      cpu_credits = var.cpu_credits
    }
  }

  tags        = merge(var.tags, { Name = each.key })
  volume_tags = length(var.volume_tags) > 0 ? merge(var.tags, var.volume_tags) : null

  lifecycle {
    ignore_changes = [ami]
  }
}

resource "aws_eip" "this" {
  for_each = var.associate_elastic_ip ? local.instances : {}

  domain   = "vpc"
  instance = aws_instance.this[each.key].id

  tags = merge(var.tags, { Name = "${each.key}-eip" })
}

resource "aws_ebs_volume" "this" {
  for_each = local.additional_volumes

  availability_zone = aws_instance.this[each.value.instance_key].availability_zone
  size              = each.value.size
  type              = each.value.type
  iops              = each.value.iops
  throughput        = each.value.throughput
  encrypted         = each.value.encrypted
  kms_key_id        = each.value.kms_key_id
  snapshot_id       = each.value.snapshot_id

  tags = merge(var.tags, each.value.tags, { Name = replace(each.key, ":", "-") })
}

resource "aws_volume_attachment" "this" {
  for_each = local.additional_volumes

  device_name = each.value.device_name
  volume_id   = aws_ebs_volume.this[each.key].id
  instance_id = aws_instance.this[each.value.instance_key].id

  stop_instance_before_detaching = each.value.stop_instance_before_detaching
}
