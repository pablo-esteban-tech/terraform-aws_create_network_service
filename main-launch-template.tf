##################################################
# LAUNCH TEMPLATES
##################################################

resource "aws_launch_template" "launch_templates" {
  depends_on = [ 
    null_resource.pre_check_main_launch_template
  ]

  for_each = local.launch_templates_map

  ##################################################
  # GENERAL
  ##################################################

  name = each.key 

  image_id = each.value.ami

  instance_type = each.value.instance_type

  update_default_version = each.value.update_default_version

  iam_instance_profile {
    arn = each.value.iam_instance_profile.arn
    name = each.value.iam_instance_profile.name
  }

  ##################################################
  # NETWORK
  ##################################################

  private_dns_name_options {
    enable_resource_name_dns_a_record = each.value.private_dns_name_options.enable_resource_name_dns_a_record
    hostname_type = each.value.private_dns_name_options.hostname_type
  }

  network_interfaces {
    associate_public_ip_address = each.value.networking.assign_public_ip_address
    delete_on_termination = each.value.networking.delete_on_termination
    security_groups = each.value.security_group_ids
  }

  ##################################################
  # SSH KEY
  ##################################################

  key_name = each.value.key_name

  ##################################################
  # STORAGE
  ##################################################

  ebs_optimized = each.value.ebs_optimized

  dynamic "block_device_mappings" {
    for_each = each.value.additional_ebs_volumes

    content {
      device_name = block_device_mappings.value.device_name
      virtual_name = block_device_mappings.value.virtual_name

      ebs {
        volume_size = block_device_mappings.value.volume_options.size
        volume_type = block_device_mappings.value.volume_options.type
        iops = block_device_mappings.value.volume_options.iops

        snapshot_id = block_device_mappings.value.snapshot_id

        delete_on_termination = block_device_mappings.value.delete_on_termination

        encrypted = block_device_mappings.value.encryption.encrypted
        kms_key_id = block_device_mappings.value.encryption.kms_key_id
      }
    }
  }

  ##################################################
  # STATE OPTIONS
  ##################################################

  disable_api_stop = each.value.state_options.stop_protection

  disable_api_termination = each.value.state_options.termination_protection

  instance_initiated_shutdown_behavior = each.value.state_options.shutdown_behavior

  hibernation_options {
    configured = each.value.state_options.support_hibernation
  }

  maintenance_options {
    auto_recovery = each.value.state_options.automatic_recovery
  }

  monitoring {
    enabled = each.value.state_options.detailed_monitoring
  }

  ##################################################
  # METADATA
  ################################################## 

  metadata_options {
    http_endpoint = each.value.metadata_service.enabled

    http_tokens = each.value.metadata_service.require_tokens

    instance_metadata_tags = each.value.metadata_service.access_tags

    http_protocol_ipv6 = each.value.metadata_service.http_protocol_ipv6

    http_put_response_hop_limit = each.value.metadata_service.http_put_response_hop_limit
  }

  ##################################################
  # MISC
  ################################################## 

  cpu_options {
    core_count = each.value.cpu_options.core_count
    threads_per_core = each.value.cpu_options.threads_per_core
  }

  instance_market_options {
    market_type = each.value.market_options.market_type

    spot_options {
      max_price = each.value.market_options.spot_options.max_price

      instance_interruption_behavior = each.value.market_options.spot_options.instance_interruption_behavior

      spot_instance_type = each.value.market_options.spot_options.request_type
    }
  }

  user_data = each.value.user_data

  tag_specifications {
    resource_type = each.value.tag_specifications.resource_type
    tags = each.value.tag_specifications.tags
  }

  tags = each.value.tags
}