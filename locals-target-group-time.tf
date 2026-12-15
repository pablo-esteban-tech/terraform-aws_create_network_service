locals {
  ##################################################
  # TARGET GROUP - TIME
  ##################################################

  # map con todos los objetos de los target groups, donde muchas de sus propiedades se convierten en strings para ser valorados por el recurso time_static.target_group_modification
  target_group_for_time_trigger_map = (
    null_resource.pre_check_all_target_groups_attached != null ?
      {
        for key, value in merge(
          local.target_groups_linked_to_nlb_map, 
          local.target_groups_linked_to_alb_map
        ) :
        key => {
          ##################################################
          # TARGET CONFIG
          ##################################################

          protocol = value.tags.protocol

          instance_port = value.tags.instance_port

          deregistration_delay = value.target_config.deregistration_delay

          control_port = value.target_config.control_port

          ##################################################
          # TARGET CONFIG - HEALTH CHECK
          ##################################################

          health_check_enabled = value.tags.health_check_enabled

          health_check_protocol = value.tags.health_check_protocol

          health_check_interval = value.tags.health_check_interval

          health_check_port = value.tags.health_check_port

          health_check_healthy_threshold = value.target_config.health_check.healthy_threshold

          health_check_matcher = value.target_config.health_check.matcher

          health_check_path = value.target_config.health_check.path

          health_check_timeout = value.target_config.health_check.timeout

          health_check_unhealthy_threshold = value.target_config.health_check.unhealthy_threshold

          ##################################################
          # TARGET CONFIG - ATTACHMENT
          ##################################################

          attached_auto_scaling_groups_names = value.tags.attached_auto_scaling_groups_names

          attached_instances_names = value.tags.attached_instances_names

          ##################################################
          # LOAD BALANCER CONFIG
          ##################################################
          
          load_balancer_name = value.tags.load_balancer_name

          load_balancer_type_attached = value.tags.load_balancer_type_attached

          load_balancing_algorithm_type = value.load_balancing_config.load_balancing_algorithm_type

          load_balancing_anomaly_mitigation = value.load_balancing_config.load_balancing_anomaly_mitigation

          slow_start = value.load_balancing_config.slow_start

          dns_failover_minimum_healthy_targets_count = value.load_balancing_config.dns_failover.minimum_healthy_targets_count

          dns_failover_minimum_healthy_targets_percentage = value.load_balancing_config.dns_failover.minimum_healthy_targets_percentage
          
          stickiness_enabled = value.tags.stickiness_enabled

          stickiness_type = value.tags.stickiness_type

          stickiness_cookie_name = value.load_balancing_config.stickiness.cookie_name

          stickiness_cookie_duration = value.load_balancing_config.stickiness.cookie_duration

          vpc_id = value.tags.vpc_id

          ##################################################
          # MISC
          ##################################################

          tags_names = join(
            ",",
            keys(value.tags)
          )

          tags_values = join(
            ",",
            compact([
              for key_tag, value_tag in value.tags :
              value_tag
            ])
          )
        }
      }
    :
      {}
  )
}