#################################################
# TARGET GROUP - MAIN
#################################################

resource "aws_lb_target_group" "target_groups" {
  depends_on = [ 
    null_resource.pre_check_main_target_group
  ]

  for_each = local.target_groups_main_map

  #################################################
  # GENERAL
  #################################################

  name = each.key

  #################################################
  # TARGET CONFIG
  #################################################

  target_type = each.value.target_config.target_type

  port = each.value.target_config.instance_port
  protocol = each.value.target_config.protocol

  vpc_id   = each.value.vpc_id 

  deregistration_delay = each.value.target_config.deregistration_delay

  slow_start = each.value.load_balancing_config.slow_start 

  target_control_port = each.value.target_config.control_port

  #################################################
  # TARGET CONFIG - HEALTH CHECK
  #################################################

  health_check {
    enabled = each.value.target_config.health_check.enabled

    protocol = each.value.target_config.health_check.protocol
    port = each.value.target_config.health_check.port

    healthy_threshold = each.value.target_config.health_check.healthy_threshold
    unhealthy_threshold = each.value.target_config.health_check.unhealthy_threshold

    interval = each.value.target_config.health_check.interval
    timeout = each.value.target_config.health_check.timeout

    matcher = each.value.target_config.health_check.matcher
    path = each.value.target_config.health_check.path
  }

  dynamic "target_health_state" {
    for_each = each.value.target_config.health_check.target_health_state

    content {
      enable_unhealthy_connection_termination = target_health_state.value.enable_unhealthy_connection_termination

      unhealthy_draining_interval = target_health_state.value.unhealthy_draining_interval
    }
  }

  #################################################
  # LOAD BALANCING CONFIG
  #################################################

  load_balancing_algorithm_type = each.value.load_balancing_config.load_balancing_algorithm_type

  load_balancing_anomaly_mitigation = each.value.load_balancing_config.load_balancing_anomaly_mitigation

  target_group_health {
    dns_failover {
      minimum_healthy_targets_count = each.value.load_balancing_config.dns_failover.minimum_healthy_targets_count

      minimum_healthy_targets_percentage = each.value.load_balancing_config.dns_failover.minimum_healthy_targets_percentage
    }
  }

  stickiness {
    enabled = each.value.load_balancing_config.stickiness.enabled

    type = each.value.load_balancing_config.stickiness.type

    cookie_duration = each.value.load_balancing_config.stickiness.cookie_duration

    cookie_name = each.value.load_balancing_config.stickiness.cookie_name
  }

  #################################################
  # MISC
  #################################################

  tags = each.value.tags
}

#################################################
# TARGET GROUP - TARGET CONFIG - ATTACHMENT - INSTANCES
#################################################

resource "aws_lb_target_group_attachment" "target_group_attachment_instances" {
  depends_on = [ 
    null_resource.pre_check_main_target_group_complement
  ]

  for_each = local.target_groups_instances_attached

  #################################################
  # GENERAL
  #################################################

  target_group_arn = aws_lb_target_group.target_groups[each.value.target_group_name].arn

  target_id = each.value.id

  port = each.value.port
}

#################################################
# TARGET GROUP - TARGET CONFIG - ATTACHMENT - ASG
#################################################

resource "aws_autoscaling_traffic_source_attachment" "target_group_attachment_asg" {
  depends_on = [ 
    null_resource.pre_check_main_target_group_complement
  ]

  for_each = local.target_groups_asg_attachment

  #################################################
  # GENERAL
  #################################################

  autoscaling_group_name = each.value.auto_scaling_group_name

  traffic_source {
    identifier = aws_lb_target_group.target_groups[each.value.target_group_name].arn

    type = each.value.type
  }
}