locals {
  ##################################################
  # LOAD BALANCER - TIME
  ##################################################

  # un map que une a los LBs de todos los tipos tras haber sido pulidos, y obtiene algunas de sus caracteristicas y las convierte en strings para ser utilizadas por el bloque trigger del recurso time_static.load_balancer_modification
  load_balancer_for_time_trigger_map = {
    for key, value in merge(
      local.__application_load_balancers_map,
      local.__network_load_balancers_map
    ) :
    key => {
      ##################################################
      # GENERAL
      ##################################################

      availability_zones = value.tags.availability_zones
      load_balancer_type = value.tags.load_balancer_type

      ##################################################
      # LISTENERS
      ##################################################

      listeners_names = join(
        ",",
        keys(value.listeners)
      )

      listeners_protocols = join(
        ",", 
        [
          for key_list, value_list in value.listeners :
          value_list.protocol
        ]
      )

      listeners_ports = join(
        ",", 
        [
          for key_list, value_list in value.listeners :
          value_list.port
        ]
      )

      rules_names = join(
        ",",
        flatten([
          for key_list, value_list in local.__load_balancer_listeners_per_lb_map[key] :
          keys(
            local.__load_balancer_listeners_rules_per_listener_map[value_list.listener_complete_name]
          )
        ])
      )

      rules_priorities = join(
        ",",
        flatten([
          for key_list, value_list in local.__load_balancer_listeners_per_lb_map[key] :
          [
            for key_rule, value_rule in local.__load_balancer_listeners_rules_per_listener_map[value_list.listener_complete_name] :
            value_rule.priority
            if (
              value_rule.priority != null
            )
          ]
        ])
      )

      rules_actions_amount = join(
        ",",
        flatten([
          for key_list, value_list in local.__load_balancer_listeners_per_lb_map[key] :
          [
            for key_rule, value_rule in local.__load_balancer_listeners_rules_per_listener_map[value_list.listener_complete_name] :
            join(
              ":",
              [
                key_rule,
                length(value_rule.actions)
              ]
            )
          ]
        ])
      )

      rules_actions_types = join(
        ",",
        flatten([
          for key_list, value_list in local.__load_balancer_listeners_per_lb_map[key] :
          [
            for key_rule, value_rule in local.__load_balancer_listeners_rules_per_listener_map[value_list.listener_complete_name] :
            join(
              ":",
              [
                key_rule,
                join(
                  " ",
                  flatten([
                    for i in local.load_balancer_listener_rules_allowed_actions :
                    [
                      for j in value_rule.actions :
                      i
                      if (
                        (
                          can(j[replace(i, "-", "_")])
                        ) && (
                          j[replace(i, "-", "_")] != null
                        )
                      )
                    ]
                  ])
                )
              ]
            )
          ]
        ])
      )

      ##################################################
      # SECURITY
      ##################################################

      security_group_ids = value.tags.security_group_ids
      security_group_names = value.tags.security_group_names
      desync_mitigation_mode = value.security_config.desync_mitigation_mode

      ##################################################
      # NETWORKING
      ##################################################

      subnet_ids = value.tags.subnet_ids
      subnet_names = value.tags.subnet_names

      ##################################################
      # LOGGING
      ##################################################

      access_logs_enabled = value.tags.access_logs_enabled
      access_logs_bucket_name = value.tags.access_logs_bucket_name

      health_check_logs_enabled = value.tags.health_check_logs_enabled
      health_check_logs_bucket_name = value.tags.health_check_logs_bucket_name
      
      connection_logs_enabled = value.tags.connection_logs_enabled
      connection_logs_bucket_name = value.tags.connection_logs_bucket_name

      ##################################################
      # ALB CONFIG
      ##################################################

      drop_invalid_header_fields = (
        value.application_lb_config != null ?
          value.application_lb_config.http_config.drop_invalid_header_fields
        :
          null
      )
      
      enable_http2 = (
        value.application_lb_config != null ?
          value.application_lb_config.http_config.enable_http2
        :
          null
      )

      preserve_host_header = (
        value.application_lb_config != null ?
          value.application_lb_config.http_config.preserve_host_header
        :
          null
      )

      enable_tls_version_and_cipher_suite_headers = (
        value.application_lb_config != null ?
          value.application_lb_config.http_config.enable_tls_version_and_cipher_suite_headers
        :
          null
      )

      enable_xff_client_port = (
        value.application_lb_config != null ?
          value.application_lb_config.http_config.enable_xff_client_port
        :
          null
      )

      xff_header_processing_mode = (
        value.application_lb_config != null ?
          value.application_lb_config.http_config.xff_header_processing_mode
        :
          null
      )

      idle_timeout = (
        value.application_lb_config != null ?
          value.application_lb_config.idle_timeout
        :
          null
      )

      ##################################################
      # NLB CONFIG
      ##################################################

      dns_record_client_routing_policy = (
        value.network_lb_config != null ?
          value.network_lb_config.dns_record_client_routing_policy
        :
          null
      )

      enforce_security_group_inbound_rules_on_private_link_traffic = (
        value.network_lb_config != null ?
          value.network_lb_config.enforce_security_group_inbound_rules_on_private_link_traffic
        :
          null
      )

      secondary_ips_auto_assigned_per_subnet = (
        value.network_lb_config != null ?
          value.network_lb_config.secondary_ips_auto_assigned_per_subnet
        :
          null
      )

      ##################################################
      # DNS RECORD
      ##################################################

      dns_record_created = value.tags.dns_record_created
      dns_record_type = value.tags.dns_record_type
      dns_record_name = (
        value.dns_record_config != null ?
          value.dns_record_config.name 
        : 
          null
      )

      ##################################################
      # MISC
      ##################################################
      
      enable_cross_zone_load_balancing = value.tags.enable_cross_zone_load_balancing
      
      enable_deletion_protection = value.enable_deletion_protection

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
}