##################################################
# LOAD BALANCER - NLB CONFIG
##################################################

resource "null_resource" "pre_check_load_balancer_nlb_config_dns_record_client_routing_policy_value" {
  depends_on = [
    null_resource.pre_check_load_balancer_alb_config_conflicts_with_nlb_config
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in local.__network_load_balancers_map : 
          false 
          if (
            (
              value.network_lb_config.dns_record_client_routing_policy != null
            ) && (
              ! contains(
                local.load_balancer_nlb_config_dns_record_client_routing_policy_allowed_values,
                value.network_lb_config.dns_record_client_routing_policy
              )
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Network Load Balancers, se ha proporcionado un valor incorrecto en la propiedad network_lb_config.dns_record_client_routing_policy . Debe tener uno de los siguientes valores: ${join(",", local.load_balancer_nlb_config_dns_record_client_routing_policy_allowed_values)} ."
    }
  }
}

resource "null_resource" "pre_check_load_balancer_nlb_config_enforce_sg_in_rules_on_private_link_value" {
  depends_on = [
    null_resource.pre_check_load_balancer_nlb_config_dns_record_client_routing_policy_value
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in local.__network_load_balancers_map : 
          false 
          if (
            (
              value.network_lb_config.enforce_security_group_inbound_rules_on_private_link_traffic != null
            ) && (
              ! contains(
                local.load_balancer_nlb_config_enforce_security_group_inbound_rules_on_private_link_traffic_allowed_values,
                value.network_lb_config.enforce_security_group_inbound_rules_on_private_link_traffic
              )
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Network Load Balancers, se ha proporcionado un valor incorrecto en la propiedad network_lb_config.enforce_security_group_inbound_rules_on_private_link_traffic . Debe tener uno de los siguientes valores: ${join(",", local.load_balancer_nlb_config_enforce_security_group_inbound_rules_on_private_link_traffic_allowed_values)} ."
    }
  }
}

resource "null_resource" "pre_check_load_balancer_nlb_config_secondary_ips_auto_assigned_per_subnet_value" {
  depends_on = [
    null_resource.pre_check_load_balancer_nlb_config_enforce_sg_in_rules_on_private_link_value
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in local.__network_load_balancers_map : 
          false 
          if (
            (
              value.network_lb_config.secondary_ips_auto_assigned_per_subnet != null
            ) && (
              (
                value.network_lb_config.secondary_ips_auto_assigned_per_subnet < 0
              ) || (
                value.network_lb_config.secondary_ips_auto_assigned_per_subnet > 7
              )
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Network Load Balancers, se ha proporcionado un valor incorrecto en la propiedad network_lb_config.secondary_ips_auto_assigned_per_subnet . Debe ser un número entre 0 y 7."
    }
  }
}