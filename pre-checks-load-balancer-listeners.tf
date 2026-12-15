##################################################
# LOAD BALANCER - LISTENERS
##################################################

resource "null_resource" "pre_check_load_balancer_listener_port_value" {
  depends_on = [
    null_resource.pre_check_load_balancer_alb_config_conflicts_with_nlb_config
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in var.load_balancing_config : 
          [
            for key_list, value_list in value.listeners :
            false
            if (
              (
                value_list.port != null
              ) && (
                (
                  value_list.port < 1
                ) || (
                  value_list.port > 65536
                )
              )
            )
          ]
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Load Balancers, donde se indican los Listeners, se ha dado un valor incorrecto a la propiedad listeners[*].port . Debe ser un número entre 1 y 65536."
    }
  }
}

resource "null_resource" "pre_check_load_balancer_listener_port_unique_per_lb" {
  depends_on = [
    null_resource.pre_check_load_balancer_listener_port_value
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in var.load_balancing_config : 
          false 
          if (
            length([
              for key_list, value_list in value.listeners :
              value_list.port
            ]) != length(toset([
              for key_list, value_list in value.listeners :
              value_list.port
            ]))
          )
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Load Balancers, donde se indican los Listeners, se ha dado un valor incorrecto a la propiedad listeners[*].port . Debe ser un número único para cada conjunto de Listeners perteneciente al mismo LB, es decir, no puede haber más de un Listener por cada LB que utilice el mismo puerto."
    }
  }
}

resource "null_resource" "pre_check_load_balancer_listener_protocol_value" {
  depends_on = [ 
    null_resource.pre_check_load_balancer_listener_port_unique_per_lb
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in var.load_balancing_config : 
          [
            for key_list, value_list in value.listeners :
            false
            if (
              (
                value_list.protocol != null
              ) && (
                ! contains(
                  local.load_balancer_listener_protocol_allowed_values,
                  value_list.protocol
                )
              )
            )
          ]
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Load Balancers, donde se indican los Listeners, se ha dado un valor incorrecto a la propiedad listeners[*].protocol . Debe ser uno de los siguientes: ${join(",", local.load_balancer_listener_protocol_allowed_values)} ."
    }
  }
}

resource "null_resource" "pre_check_load_balancer_listener_protocol_alb_required_value" {
  depends_on = [ 
    null_resource.pre_check_load_balancer_listener_protocol_value
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in local.__application_load_balancers_map : 
          [
            for key_list, value_list in value.listeners :
            false
            if (
              (
                value_list.protocol != null
              ) && (
                ! contains(
                  local.load_balancer_listener_protocol_alb_required_values,
                  value_list.protocol
                )
              )
            )
          ]
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Application Load Balancers, donde se indican los Listeners, se ha dado un valor incorrecto a la propiedad listeners[*].protocol . Debe ser uno de los siguientes en el caso de ALBs: ${join(",", local.load_balancer_listener_protocol_alb_required_values)} ."
    }
  }
}

resource "null_resource" "pre_check_load_balancer_listener_protocol_nlb_required_value" {
  depends_on = [ 
    null_resource.pre_check_load_balancer_listener_protocol_alb_required_value
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in local.__network_load_balancers_map : 
          [
            for key_list, value_list in value.listeners :
            false
            if (
              (
                value_list.protocol != null
              ) && (
                ! contains(
                  local.load_balancer_listener_protocol_nlb_required_values,
                  value_list.protocol
                )
              )
            )
          ]
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Network Load Balancers, donde se indican los Listeners, se ha dado un valor incorrecto a la propiedad listeners[*].protocol . Debe ser uno de los siguientes en el caso de NLBs: ${join(",", local.load_balancer_listener_protocol_nlb_required_values)} ."
    }
  }
}

resource "null_resource" "pre_check_load_balancer_listener_tcp_idle_timeout_seconds_only_on_nlb" {
  depends_on = [ 
    null_resource.pre_check_load_balancer_listener_protocol_nlb_required_value
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in local.__application_load_balancers_map : 
          [
            for key_list, value_list in value.listeners :
            false
            if (
              (
                value_list.tcp_idle_timeout_seconds != null
              )
            )
          ]
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Load Balancers, donde se indican los Listeners, se ha dado valor a la propiedad listeners[*].tcp_idle_timeout_seconds , cuando solo debe tener valor en caso de tratarse de un Network Load Balancer."
    }
  }
}

resource "null_resource" "pre_check_load_balancer_listener_tcp_idle_timeout_seconds_only_if_protocol_is_tcp" {
  depends_on = [ 
    null_resource.pre_check_load_balancer_listener_tcp_idle_timeout_seconds_only_on_nlb
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in local.__network_load_balancers_map : 
          [
            for key_list, value_list in value.listeners :
            false
            if (
              (
                value_list.tcp_idle_timeout_seconds != null
              ) && (
                ! contains(
                  local.load_balancer_listener_tcp_idle_timeout_seconds_required_protocols,
                  value_list.protocol
                )
              )
            )
          ]
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Load Balancers, donde se indican los Listeners, se ha dado valor a la propiedad listeners[*].tcp_idle_timeout_seconds , cuando solo debe tener valor cuando listeners[*].protocol vale: ${join(",", local.load_balancer_listener_tcp_idle_timeout_seconds_required_protocols)} ."
    }
  }
}

resource "null_resource" "pre_check_load_balancer_listener_tcp_idle_timeout_seconds_value" {
  depends_on = [ 
    null_resource.pre_check_load_balancer_listener_tcp_idle_timeout_seconds_only_if_protocol_is_tcp
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in local.__network_load_balancers_map : 
          [
            for key_list, value_list in value.listeners :
            false
            if (
              (
                value_list.tcp_idle_timeout_seconds != null
              ) && (
                (
                  value_list.tcp_idle_timeout_seconds < 60
                ) || (
                  value_list.tcp_idle_timeout_seconds > 6000
                ) 
              )
            )
          ]
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Load Balancers, donde se indican los Listeners, se ha dado un valor incorrecto a la propiedad listeners[*].tcp_idle_timeout_seconds . Debe ser un número entre 60 y 6000."
    }
  }
}

##################################################
# LOAD BALANCER - LISTENERS - TLS OPTIONS
##################################################

resource "null_resource" "pre_check_load_balancer_listener_tls_options_only_if_secure_protocol" {
  depends_on = [ 
    null_resource.pre_check_load_balancer_listener_tcp_idle_timeout_seconds_value
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in var.load_balancing_config : 
          [
            for key_list, value_list in value.listeners :
            false
            if (
              (
                (
                  value_list.tls_options != null
                ) && (
                  value_list.protocol != null
                ) && (
                  ! contains(
                    local.load_balancer_listener_tls_options_protocol_required_values,
                    value_list.protocol
                  )
                )
              ) || (
                (
                  value_list.tls_options != null
                ) && (
                  value_list.protocol == null
                )
              )
            )
          ]
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Load Balancers, donde se indican los Listeners, si se da valor al objeto listeners[*].tls_options , es necesario que listeners[*].protocol tenga uno de los siguientes valores: ${join(",", local.load_balancer_listener_tls_options_protocol_required_values)} ."
    }
  }
}

resource "null_resource" "pre_check_load_balancer_listener_tls_options_required_if_secure_protocol" {
  depends_on = [ 
    null_resource.pre_check_load_balancer_listener_tls_options_only_if_secure_protocol
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in var.load_balancing_config : 
          [
            for key_list, value_list in value.listeners :
            false
            if (
              (
                value_list.protocol != null
              ) && (
                contains(
                  local.load_balancer_listener_tls_options_protocol_required_values,
                  value_list.protocol
                )
              ) && (
                value_list.tls_options == null
              )
            )
          ]
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Load Balancers, donde se indican los Listeners, se debe dar valor al objeto listeners[*].tls_options , y como mínimo indicar opciones para un certificado, en caso de que listeners[*].protocol tenga uno de los siguientes valores: ${join(",", local.load_balancer_listener_tls_options_protocol_required_values)} ."
    }
  }
}

resource "null_resource" "pre_check_load_balancer_listener_tls_options_certificate_new_conflicts_with_existing" {
  depends_on = [ 
    null_resource.pre_check_load_balancer_listener_tls_options_required_if_secure_protocol
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in var.load_balancing_config : 
          [
            for key_list, value_list in value.listeners :
            false
            if (
              (
                value_list.tls_options != null
              ) && (
                value_list.tls_options.certificate != null
              ) && (
                (
                  (
                    value_list.tls_options.certificate.new != null
                  ) && (
                    value_list.tls_options.certificate.existing != null
                  )
                ) || (
                  (
                    value_list.tls_options.certificate.new == null
                  ) && (
                    value_list.tls_options.certificate.existing == null
                  )
                )
              )
              
            )
          ]
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Load Balancers, donde se indican los Listeners, si se da valor al objeto listeners[*].tls_options.certificate, es necesario indicar una de sus cláusulas, o bien new o bien existing, pero no ambas a la vez."
    }
  }
}

resource "null_resource" "pre_check_load_balancer_listener_tls_options_alpn_policy_only_if_protocol_tls" {
  depends_on = [ 
    null_resource.pre_check_load_balancer_listener_tls_options_certificate_new_conflicts_with_existing
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in var.load_balancing_config : 
          [
            for key_list, value_list in value.listeners :
            false
            if (
              (
                (
                  value_list.tls_options != null
                ) && (
                  value_list.tls_options.alpn_policy != null
                ) && (
                  ! contains(
                    local.load_balancer_listener_alpn_policy_protocol_required_values,
                    value_list.protocol
                  )
                )
              ) || (
                (
                  value_list.tls_options != null
                ) && (
                  value_list.protocol == null
                )
              )
            )
          ]
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Load Balancers, donde se indican los Listeners, si se da valor al objeto listeners[*].tls_options.alpn_policy , es necesario que listeners[*].protocol tenga uno de los siguientes valores: ${join(",", local.load_balancer_listener_alpn_policy_protocol_required_values)} ."
    }
  }
}

resource "null_resource" "pre_check_load_balancer_listener_tls_options_alpn_policy_value" {
  depends_on = [ 
    null_resource.pre_check_load_balancer_listener_tls_options_alpn_policy_only_if_protocol_tls
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in var.load_balancing_config : 
          [
            for key_list, value_list in value.listeners :
            false
            if (
              (
                (
                  value_list.tls_options != null
                ) && (
                  value_list.tls_options.alpn_policy != null
                ) && (
                  ! contains(
                    local.load_balancer_listener_alpn_policy_allowed_values,
                    value_list.tls_options.alpn_policy
                  )
                )
              )
            )
          ]
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Load Balancers, donde se indican los Listeners, no se ha dado un valor correcto a listeners[*].tls_options.alpn_policy . Los valores permitidos son: ${join(",", local.load_balancer_listener_alpn_policy_allowed_values)} ."
    }
  }
}

##################################################
# LOAD BALANCER - LISTENERS - HTTP RESPONSE
##################################################

resource "null_resource" "pre_check_load_balancer_http_response_value_only_if_alb" {
  depends_on = [ 
    null_resource.pre_check_load_balancer_listener_tls_options_alpn_policy_value
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in var.load_balancing_config : 
          [
            for key_list, value_list in value.listeners :
            false
            if (
              (
                (
                  value_list.routing_http_response != null
                ) && (
                  value.application_lb_config == null
                )
              )
            )
          ]
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Load Balancers, donde se indican los Listeners, se ha dado valor al objeto listeners[*].routing_http_response , en un LB que no se ha definido como ALB. Este objeto solo debe tener valor en ALBs."
    }
  }
}

resource "null_resource" "pre_check_load_balancer_http_response_access_control_allow_origin_match_regex" {
  depends_on = [ 
    null_resource.pre_check_load_balancer_http_response_value_only_if_alb
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in var.load_balancing_config : 
          [
            for key_list, value_list in value.listeners :
            false
            if (
              (
                (
                  value_list.routing_http_response != null
                ) && (
                  value_list.routing_http_response.access_control.allow_origin != null
                ) && (
                  ! can(regex(
                    local.load_balancer_http_response_access_control_allow_origin_match_regex,
                    value_list.routing_http_response.access_control.allow_origin
                  ))
                )
              )
            )
          ]
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Load Balancers, donde se indican los Listeners, no se ha dado un valor correcto a listeners[*].routing_http_response.access_control.allow_origin . Debe tener el formato de una URL."
    }
  }
}

resource "null_resource" "pre_check_load_balancer_http_response_access_control_allow_method_value" {
  depends_on = [ 
    null_resource.pre_check_load_balancer_http_response_access_control_allow_origin_match_regex
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in var.load_balancing_config : 
          [
            for key_list, value_list in value.listeners :
            [
              for i in split(
                ",",
                value_list.routing_http_response.access_control.allow_methods
              ) :
              false 
              if (
                ! contains(
                  local.load_balancer_http_response_access_control_allow_methods_allowed_values,
                  # si la string comienza con espacio, se le quita
                  substr(i, 0, 1) == " " ?
                    substr(i, 1, -1)
                  : 
                    i
                )
              )
            ]
            if (
              (
                (
                  value_list.routing_http_response != null
                ) && (
                  value_list.routing_http_response.access_control.allow_methods != null
                )
              )
            )
          ]
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Load Balancers, donde se indican los Listeners, no se ha dado un valor correcto a listeners[*].routing_http_response.access_control.allow_methods . Los valores permitidos son: ${join(",", local.load_balancer_http_response_access_control_allow_methods_allowed_values)} ."
    }
  }
}

resource "null_resource" "pre_check_load_balancer_http_response_access_control_allow_headers_value" {
  depends_on = [ 
    null_resource.pre_check_load_balancer_http_response_access_control_allow_method_value
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in var.load_balancing_config : 
          [
            for key_list, value_list in value.listeners :
            [
              for i in split(
                ",",
                value_list.routing_http_response.access_control.allow_headers
              ) :
              false 
              if (
                ! contains(
                  local.load_balancer_http_response_access_control_allow_headers_allowed_values,
                  # si la string comienza con espacio, se le quita
                  substr(i, 0, 1) == " " ?
                    substr(i, 1, -1)
                  : 
                    i
                )
              )
            ]
            if (
              (
                (
                  value_list.routing_http_response != null
                ) && (
                  value_list.routing_http_response.access_control.allow_headers != null
                )
              )
            )
          ]
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Load Balancers, donde se indican los Listeners, no se ha dado un valor correcto a listeners[*].routing_http_response.access_control.allow_headers . Los valores permitidos son: ${join(",", local.load_balancer_http_response_access_control_allow_headers_allowed_values)} ."
    }
  }
}

resource "null_resource" "pre_check_load_balancer_http_response_access_control_expose_headers_value" {
  depends_on = [ 
    null_resource.pre_check_load_balancer_http_response_access_control_allow_headers_value
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in var.load_balancing_config : 
          [
            for key_list, value_list in value.listeners :
            [
              for i in split(
                ",",
                value_list.routing_http_response.access_control.expose_headers
              ) :
              false 
              if (
                ! contains(
                  local.load_balancer_http_response_access_control_expose_headers_allowed_values,
                  # si la string comienza con espacio, se le quita
                  substr(i, 0, 1) == " " ?
                    substr(i, 1, -1)
                  : 
                    i
                )
              )
            ]
            if (
              (
                (
                  value_list.routing_http_response != null
                ) && (
                  value_list.routing_http_response.access_control.expose_headers != null
                )
              )
            )
          ]
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Load Balancers, donde se indican los Listeners, no se ha dado un valor correcto a listeners[*].routing_http_response.access_control.expose_headers . Los valores permitidos son: ${join(",", local.load_balancer_http_response_access_control_expose_headers_allowed_values)} ."
    }
  }
}

resource "null_resource" "pre_check_load_balancer_http_response_access_control_max_age_value" {
  depends_on = [ 
    null_resource.pre_check_load_balancer_http_response_access_control_expose_headers_value
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in var.load_balancing_config : 
          [
            for key_list, value_list in value.listeners :
            false
            if (
              (
                (
                  value_list.routing_http_response != null
                ) && (
                  value_list.routing_http_response.access_control.max_age != null
                ) && (
                  (
                    value_list.routing_http_response.access_control.max_age < 0
                  ) || (
                    value_list.routing_http_response.access_control.max_age > 86400
                  )
                )
              )
            )
          ]
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Load Balancers, donde se indican los Listeners, no se ha dado un valor correcto a listeners[*].routing_http_response.access_control.expose_headers . Debe ser un nñumero entre 0 y 86400."
    }
  }
}

##################################################
# LOAD BALANCER - LISTENERS - RULES
##################################################

resource "null_resource" "pre_check_load_balancer_listener_rules_at_least_one_declared" {
  depends_on = [ 
    null_resource.pre_check_load_balancer_http_response_access_control_max_age_value
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in var.load_balancing_config : 
          [
            for key_list, value_list in value.listeners :
            false 
            if (
              length(keys(value_list.rules)) < 1
            )
          ]
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Load Balancers, donde se indican los Listeners, no se ha indicado en listeners[*].rules ninguna regla. Es necesario indicar al menos una por cada listener."
    }
  }
}

resource "null_resource" "pre_check_load_balancer_listener_rules_nlb_amount" {
  depends_on = [ 
    null_resource.pre_check_load_balancer_listener_rules_at_least_one_declared
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in local.__network_load_balancers_map : 
          [
            for key_list, value_list in value.listeners :
            false 
            if (
              length(keys(value_list.rules)) != 1
            )
          ]
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Network Load Balancers, donde se indican los Listeners, o bien no se han indicado en listeners[*].rules ninguna regla o más de una. Los Listeners asociados a NLBs solo pueden tener una regla, no están permitidas las reglas adicionales."
    }
  }
}

resource "null_resource" "pre_check_load_balancer_listener_rules_actions_amount" {
  depends_on = [ 
    null_resource.pre_check_load_balancer_listener_rules_nlb_amount
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in var.load_balancing_config : 
          [
            for key_list, value_list in value.listeners :
            [
              for key_rule, value_rule in value_list.rules :
              false 
              if (
                (
                  length(
                    value_rule.actions
                  ) < 1
                ) || (
                  length(
                    value_rule.actions
                  ) > 5000
                )
              )
            ]
          ]
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Load Balancers, donde se indican los Listeners, o bien no se ha indicado en listeners[*].rules[*].actions ninguna acción, o se han indicado demasiadas. Es necesario indicar al menos una y como máximo 5000 por cada regla."
    }
  }
}

resource "null_resource" "pre_check_load_balancer_listener_rules_blocks_mutually_exclusive" {
  depends_on = [ 
    null_resource.pre_check_load_balancer_listener_rules_actions_amount
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in var.load_balancing_config : 
          [
            for key_list, value_list in value.listeners :
            [
              for key_rule, value_rule in value_list.rules :
              [
                for i in value_rule.actions :
                false
                if (
                  length(
                    [
                      for j in local.load_balancer_listener_rules_allowed_actions :
                      true 
                      if (
                        i[replace(j, "-", "_")] != null
                      )
                    ]
                  ) != 1
                )
              ]
            ]
          ]
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Load Balancers, donde se indican los Listeners, se han indicado en listeners[*].rules ninguno o más de uno de los bloques que definen la clase de acción a realizar. Esto no está permitido, solamente uno de los siguientes bloques puede tener valor en cada objeto de acción definido: ${join(",", local.load_balancer_listener_rules_allowed_actions )} ."
    }
  }
}

resource "null_resource" "pre_check_load_balancer_listener_rules_alb_allowed" {
  depends_on = [ 
    null_resource.pre_check_load_balancer_listener_rules_blocks_mutually_exclusive
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in local.__application_load_balancers_map : 
          [
            for key_list, value_list in value.listeners :
            [
              for key_rule, value_rule in value_list.rules :
              [
                for i in value_rule.actions :
                false
                if (
                  (
                    length(
                      [
                        for j in local.load_balancer_listener_rules_allowed_actions :
                        true 
                        if (
                          i[replace(j, "-", "_")] != null
                        )
                      ]
                    ) != 1
                  ) || (
                    length(
                      [
                        for j in local.load_balancer_listener_rules_alb_unallowed_actions :
                        true 
                        if (
                          i[replace(j, "-", "_")] != null
                        )
                      ]
                    ) > 0
                  )
                )
              ]
            ]
          ]
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Application Load Balancers, donde se indican los Listeners, o bien se han indicado en listeners[*].rules ninguno o más de uno de los bloques que definen la clase de acción a realizar, permitidas por ALBs: ${join(",", local.load_balancer_listener_rules_alb_allowed_actions )} ; o bien se ha dado valor a alguno de los bloques que definen reglas no permitidas por ALBs: ${join(",", local.load_balancer_listener_rules_alb_unallowed_actions )} ."
    }
  }
}

# TODO test
resource "null_resource" "pre_check_load_balancer_listener_rules_alb_required_actions" {
  depends_on = [ 
    null_resource.pre_check_load_balancer_listener_rules_alb_allowed
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in local.__application_load_balancers_map : 
          [
            for key_list, value_list in value.listeners :
            [
              for key_rule, value_rule in value_list.rules :
              false
              # se retorna false (haciendo que el check falle) si la cantidad de acciones de esta regla cuya accion asociada es una de las requeridas es 0, es decir, si en esta regla no se incluye ninguna accion de las requeridas
              if (
                length([
                  for i in value_rule.actions :
                  # se devuelve el valor de la accion (aunque podria devolverse cualquier cosa) en caso de que la accion asociada sea una de las requeridas
                  i
                  if (
                    # para comprobar si la accion actual es una de las requeridas, se recorren los nombres de las acciones requeridas, en busca de aquella que no sea null, y no se devuelve ninguna de ellas si no se encuentra
                    length(
                      [
                        for j in local.load_balancer_listener_rules_alb_required_actions :
                        j 
                        if (
                          i[replace(j, "-", "_")] != null
                        )
                      ]
                    ) > 0
                  )
                ]) < 1
              )
            ]
          ]
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Application Load Balancers, donde se indican las acciones de las reglas de los Listeners, es necesario indicar, por cada regla, una acción de los siguientes tipos: ${join(",", local.load_balancer_listener_rules_alb_required_actions )} ."
    }
  }
}

resource "null_resource" "pre_check_load_balancer_listener_rules_nlb_allowed" {
  depends_on = [ 
    null_resource.pre_check_load_balancer_listener_rules_alb_required_actions
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in local.__network_load_balancers_map : 
          [
            for key_list, value_list in value.listeners :
            [
              for key_rule, value_rule in value_list.rules :
              [
                for i in value_rule.actions :
                false
                if (
                  (
                    length(
                      [
                        for j in local.load_balancer_listener_rules_nlb_allowed_actions :
                        true 
                        if (
                          i[replace(j, "-", "_")] != null
                        )
                      ]
                    ) != 1
                  ) || (
                    length(
                      [
                        for j in local.load_balancer_listener_rules_nlb_unallowed_actions :
                        true 
                        if (
                          i[replace(j, "-", "_")] != null
                        )
                      ]
                    ) > 0
                  )
                )
              ]
            ]
          ]
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Network Load Balancers, donde se indican los Listeners, o bien se han indicado en listeners[*].rules ninguno o más de uno de los bloques que definen la clase de acción a realizar, permitidas por NLBs: ${join(",", local.load_balancer_listener_rules_nlb_allowed_actions )} ; o bien se ha dado valor a alguno de los bloques que definen reglas no permitidas por NLBs: ${join(",", local.load_balancer_listener_rules_nlb_unallowed_actions )} ."
    }
  }
}

resource "null_resource" "pre_check_load_balancer_listener_rules_no_repeated_actions" {
  depends_on = [ 
    null_resource.pre_check_load_balancer_listener_rules_nlb_allowed
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in var.load_balancing_config : 
          [
            for key_list, value_list in value.listeners :
            [
              for key_rule, value_rule in value_list.rules :
              [
                for i in local.load_balancer_listener_rules_allowed_actions :
                false
                if (
                  length(
                    [
                      for j in value_rule.actions :
                      true 
                      if (
                        j[replace(i, "-", "_")] != null
                      )
                    ]
                  ) > 1
                )
              ]
            ]
          ]
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Load Balancers, donde se indican los Listeners, se han indicado en un mismo array listeners[*].rules[*].actions[*] más de una acción del mismo tipo (forward, fixed_response, etc). Esto no está permitdo, en cada regla de listener puede haber como máximo una acción de cada tipo."
    }
  }
}

resource "null_resource" "pre_check_load_balancer_listener_rules_one_default_per_listener" {
  depends_on = [ 
    null_resource.pre_check_load_balancer_listener_rules_no_repeated_actions
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in var.load_balancing_config : 
          [
            for key_list, value_list in value.listeners :
            false
            if (
              length(
                [
                  for key_rule, value_rule in value_list.rules :
                  true 
                  if (
                    value_rule.is_default
                  )
                ]
              ) != 1
            )
          ]
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Load Balancers, donde se indican los Listeners, se ha dado un valor incorrecto a listeners[*].rules . Este map debe tener solamente una regla por defecto por cada Listener, es decir con la propiedad is_default = true ."
    }
  }

  
}

resource "null_resource" "pre_check_load_balancer_listener_rules_priority_conflicts_with_default_rule" {
  depends_on = [ 
    null_resource.pre_check_load_balancer_listener_rules_one_default_per_listener
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in var.load_balancing_config : 
          [
            for key_list, value_list in value.listeners :
            [
              for key_rule, value_rule in value_list.rules :
              false 
              if (
                (
                  value_rule.priority != null
                ) && (
                  value_rule.is_default
                )
              )
            ]
          ]
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Load Balancers, donde se indican los Listeners, se ha dado un valor incorrecto a listeners[*].rules.priority , que no debe tener valor en aquellas reglas cuya propiedad is_default valga true ."      
    }
  }
}

resource "null_resource" "pre_check_load_balancer_listener_rules_conditions_conflicts_with_default_rule" {
  depends_on = [ 
    null_resource.pre_check_load_balancer_listener_rules_priority_conflicts_with_default_rule
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in var.load_balancing_config : 
          [
            for key_list, value_list in value.listeners :
            [
              for key_rule, value_rule in value_list.rules :
              false 
              if (
                (
                  value_rule.conditions != null
                ) && (
                  value_rule.is_default
                )
              )
            ]
          ]
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Load Balancers, donde se indican los Listeners, se ha dado un valor incorrecto a listeners[*].rules.conditions , que no debe tener valor en aquellas reglas cuya propiedad is_default valga true ."      
    }
  }
}

resource "null_resource" "pre_check_load_balancer_listener_rules_conditions_required_if_not_default_rule" {
  depends_on = [ 
    null_resource.pre_check_load_balancer_listener_rules_conditions_conflicts_with_default_rule
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in var.load_balancing_config : 
          [
            for key_list, value_list in value.listeners :
            [
              for key_rule, value_rule in value_list.rules :
              false 
              if (
                (
                  value_rule.conditions == null
                ) && (
                  ! value_rule.is_default
                )
              )
            ]
          ]
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Load Balancers, donde se indican los Listeners, se ha dado un valor incorrecto a listeners[*].rules[*].conditions , que debe tener valor en aquellas reglas que no sean la por defecto, es decir, cuya propiedad is_default valga false ."      
    }
  }
}

resource "null_resource" "pre_check_load_balancer_listener_rules_transform_conflicts_with_default_rule" {
  depends_on = [ 
    null_resource.pre_check_load_balancer_listener_rules_conditions_required_if_not_default_rule
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in var.load_balancing_config : 
          [
            for key_list, value_list in value.listeners :
            [
              for key_rule, value_rule in value_list.rules :
              false 
              if (
                (
                  value_rule.transform != null
                ) && (
                  value_rule.is_default
                )
              )
            ]
          ]
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Load Balancers, donde se indican los Listeners, se ha dado un valor incorrecto a listeners[*].rules.transform , que no debe tener valor en aquellas reglas cuya propiedad is_default valga true ."      
    }
  }
}

resource "null_resource" "pre_check_load_balancer_listener_rules_priority_value" {
  depends_on = [ 
    null_resource.pre_check_load_balancer_listener_rules_transform_conflicts_with_default_rule
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in var.load_balancing_config : 
          [
            for key_list, value_list in value.listeners :
            [
              for key_rule, value_rule in value_list.rules :
              false 
              if (
                (
                  value_rule.priority != null
                ) && (
                  (
                    value_rule.priority < 1
                  ) || (
                    value_rule.priority > 50000
                  )
                )
              )
            ]
          ]
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Load Balancers, donde se indican los Listeners, se ha dado un valor incorrecto a listeners[*].rules.priority , debe ser un nñumero entre 1 y 50000."
    }
  }
}

resource "null_resource" "pre_check_load_balancer_listener_rules_priority_unique" {
  depends_on = [ 
    null_resource.pre_check_load_balancer_listener_rules_priority_value
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in local.__load_balancer_listeners_rules_per_listener_map :
          false
          if (
            length([
              for key_rule, value_rule in value :
              value_rule.priority
              if (
                value_rule.priority != null
              )
            ]) != length(toset([
              for key_rule, value_rule in value :
              value_rule.priority
              if (
                value_rule.priority != null
              )
            ]))
          )
        ]),
        false
      )

      error_message = "ERROR: en la configuración de alguno de los Load Balancers, donde se indican los Listeners, se ha dado un valor repetido a listeners[*].rules.priority . En cada lista de reglas de cada listener, no deben repetirse las prioridades."
    }
  }
}


##################################################
# LOAD BALANCER - LISTENERS - RULES - FORWARD
##################################################

resource "null_resource" "pre_check_load_balancer_listener_rules_forward_target_groups_length" {
  depends_on = [ 
    null_resource.pre_check_load_balancer_listener_rules_priority_unique
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in local.__load_balancer_listeners_forward_actions_map : 
          false
          if (
            (
              length(value.forward.target_groups) < 1
            ) || (
              length(value.forward.target_groups) > 5
            )
          )
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Load Balancers, donde se indican los Listeners, se ha dado algún valor incorrecto al list listeners[*].rules[*].actions[*].forward.target_groups , debe tener al menos una posición, y como máximo 5."
    }
  }
}

resource "null_resource" "pre_check_load_balancer_listener_rules_forward_target_groups_valid_names" {
  depends_on = [ 
    null_resource.pre_check_load_balancer_listener_rules_forward_target_groups_length
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in local.__load_balancer_listeners_forward_actions_map : 
          [
            for i in value.forward.target_groups : 
            false 
            if ! contains(
              keys(var.target_group_config),
              i.name
            )
          ]
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Load Balancers, donde se indican los Listeners, se ha dado algún valor incorrecto al list listeners[*].rules[*].actions[*].forward.target_groups , debe contener solamente nombres de Target Groups declarados en var.target_group_config ."
    }
  }
}

resource "null_resource" "pre_check_load_balancer_listener_rules_forward_target_groups_names_unique" {
  depends_on = [ 
    null_resource.pre_check_load_balancer_listener_rules_forward_target_groups_valid_names
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in local.__load_balancer_listeners_forward_actions_map : 
          [
            for i in value.forward.target_groups : 
            false 
            if (
              (
                length([
                  for i in value.forward.target_groups : 
                  i.name
                ]) != length(toset([
                  for i in value.forward.target_groups : 
                  i.name
                ]))
              )
            )
          ]
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Load Balancers, donde se indican los Listeners, se ha dado algún valor repetido al list listeners[*].rules[*].actions[*].forward.target_groups , concretamente la propiedad name , cada propiedad name dentro del mismo list no debe repetirse ."
    }
  }
}

resource "null_resource" "pre_check_load_balancer_listener_rules_forward_target_groups_weight_value" {
  depends_on = [ 
    null_resource.pre_check_load_balancer_listener_rules_forward_target_groups_names_unique
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in local.__load_balancer_listeners_forward_actions_map : 
          [
            for i in value.forward.target_groups : 
            false 
            if (
              (
                i.weight != null
              ) && (
                (
                  i.weight < 0
                ) || (
                  i.weight > 999
                )
              )
            )
          ]
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Load Balancers, donde se indican los Listeners, se ha dado algún valor incorrecto al list listeners[*].rules[*].actions[*].forward.target_groups.weight , debe ser un número entre 0 y 999."
    }
  }
}

resource "null_resource" "pre_check_load_balancer_listener_rules_forward_stickiness_duration_value" {
  depends_on = [ 
    null_resource.pre_check_load_balancer_listener_rules_forward_target_groups_weight_value
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in local.__load_balancer_listeners_forward_actions_map : 
          false 
          if (
            (
              value.forward.stickiness.duration != null
            ) && (
              (
                value.forward.stickiness.duration < 1
              ) || (
                value.forward.stickiness.duration > 604800
              )
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Load Balancers, donde se indican los Listeners, se ha dado algún valor incorrecto a la propiedad listeners[*].rules[*].actions[*].forward.stickiness.duration , debe ser un número entre 1 y 604800."
    }
  }
}

##################################################
# LOAD BALANCER - LISTENERS - RULES - FIXED RESPONSE
##################################################
 
resource "null_resource" "pre_check_load_balancer_listener_rules_fixed_response_content_type_value" {
  depends_on = [ 
    null_resource.pre_check_load_balancer_listener_rules_forward_stickiness_duration_value
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in local.__load_balancer_listeners_fixed_response_actions_map : 
          false 
          if (
            ! contains(
              local.load_balancer_listener_rule_fixed_response_content_type_allowed_values,
              value.fixed_response.content_type
            )
          )
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Load Balancers, donde se indican los Listeners, se ha dado algún valor incorrecto a listeners[*].rules[*].actions[*].fixed_response.content_type . Los valores permitidos son: ${join(",", local.load_balancer_listener_rule_fixed_response_content_type_allowed_values)} ."
    }
  }
}

resource "null_resource" "pre_check_load_balancer_listener_rules_fixed_response_message_body_methods_exclusive" {
  depends_on = [ 
    null_resource.pre_check_load_balancer_listener_rules_fixed_response_content_type_value
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in local.__load_balancer_listeners_fixed_response_actions_map : 
          false 
          if (
            length(
              [
                for i in local.load_balancer_listener_rule_fixed_response_message_body_methods : 
                true 
                if (
                  value.fixed_response.message_body[i] != null
                )                
              ]
            ) != 1
          )
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Load Balancers, donde se indican los Listeners, se ha proporcionado una configuración incorrecta del bloque listeners[*].rules[*].actions[*].fixed_response.message_body . O bien no se ha dado valor a ninguno, o a más de uno de los objetos que indican la manera en que el contenido web es obtenido: ${join(",", local.load_balancer_listener_rule_fixed_response_message_body_methods)} ."
    }
  }
}

resource "null_resource" "pre_check_load_balancer_listener_rules_fixed_response_message_body_local_file_methods_exclusive" {
  depends_on = [ 
    null_resource.pre_check_load_balancer_listener_rules_fixed_response_message_body_methods_exclusive
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in local.__load_balancer_listeners_fixed_response_actions_map : 
          false 
          if (
            (
              value.fixed_response.message_body.local_file != null
            ) && (
              length(
                [
                  for i in local.load_balancer_listener_rule_fixed_response_message_body_local_file_methods : 
                  true 
                  if (
                    value.fixed_response.message_body.local_file[i] != null
                  )                
                ]
              ) != 1
            )
          )
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Load Balancers, donde se indican los Listeners, se ha proporcionado una configuración incorrecta del bloque listeners[*].rules[*].actions[*].fixed_response.message_body.local_file . O bien no se ha dado valor a ninguno, o a más de uno de los objetos que indican la manera en que el contenido web es obtenido de un archivo local: ${join(",", local.load_balancer_listener_rule_fixed_response_message_body_local_file_methods)} ."
    }
  }
}

resource "null_resource" "pre_check_load_balancer_listener_rules_fixed_response_message_body_local_file_relative_path_regex" {
  depends_on = [ 
    null_resource.pre_check_load_balancer_listener_rules_fixed_response_message_body_local_file_methods_exclusive
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in local.__load_balancer_listeners_fixed_response_actions_map : 
          false 
          if (
            (
              value.fixed_response.message_body.local_file != null
            ) && (
              value.fixed_response.message_body.local_file.relative_path != null
            ) && (
              (
                length(value.fixed_response.message_body.local_file.relative_path) < 1
              ) || (
                ! can(regex(
                  local.load_balancer_listener_rule_fixed_response_message_body_local_file_relative_path_regex,
                  value.fixed_response.message_body.local_file.relative_path
                ))
              )
            )
          )
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Load Balancers, donde se indican los Listeners, se ha proporcionado un valor incorrecto en la propiedad listeners[*].rules[*].actions[*].fixed_response.message_body.local_file.relative_path . La string no debe comenzar por / y no debe estar vacía."
    }
  }
}

resource "null_resource" "pre_check_load_balancer_listener_rules_fixed_response_message_body_local_file_relative_module_path_regex" {
  depends_on = [ 
    null_resource.pre_check_load_balancer_listener_rules_fixed_response_message_body_local_file_relative_path_regex
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in local.__load_balancer_listeners_fixed_response_actions_map : 
          false 
          if (
            (
              value.fixed_response.message_body.local_file != null
            ) && (
              value.fixed_response.message_body.local_file.relative_module_path != null
            ) && (
              (
                length(value.fixed_response.message_body.local_file.relative_module_path) < 1
              ) || (
                ! can(regex(
                  local.load_balancer_listener_rule_fixed_response_message_body_local_file_relative_module_path_regex,
                  value.fixed_response.message_body.local_file.relative_module_path
                ))
              )
            )
          )
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Load Balancers, donde se indican los Listeners, se ha proporcionado un valor incorrecto en la propiedad listeners[*].rules[*].actions[*].fixed_response.message_body.local_file.relative_module_path . La string no debe comenzar por / ni por . y no debe estar vacía."
    }
  }
}

resource "null_resource" "pre_check_load_balancer_listener_rules_fixed_response_message_body_local_file_absolute_path_regex" {
  depends_on = [ 
    null_resource.pre_check_load_balancer_listener_rules_fixed_response_message_body_local_file_relative_module_path_regex
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in local.__load_balancer_listeners_fixed_response_actions_map : 
          false 
          if (
            (
              value.fixed_response.message_body.local_file != null
            ) && (
              value.fixed_response.message_body.local_file.absolute_path != null
            ) && (
              (
                length(value.fixed_response.message_body.local_file.absolute_path) < 1
              ) || (
                ! can(regex(
                  local.load_balancer_listener_rule_fixed_response_message_body_local_file_absolute_path_regex,
                  value.fixed_response.message_body.local_file.absolute_path
                ))
              )
            )
          )
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Load Balancers, donde se indican los Listeners, se ha proporcionado un valor incorrecto en la propiedad listeners[*].rules[*].actions[*].fixed_response.message_body.local_file.absolute_path . La string debe comenzar por / y no debe estar vacía."
    }
  }
}

resource "null_resource" "pre_check_load_balancer_listener_rules_fixed_response_message_body_web_content_url_regex" {
  depends_on = [ 
    null_resource.pre_check_load_balancer_listener_rules_fixed_response_message_body_local_file_absolute_path_regex
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in local.__load_balancer_listeners_fixed_response_actions_map : 
          false 
          if (
            (
              value.fixed_response.message_body.web_content != null
            ) && (              
              ! can(regex(
                local.load_balancer_listener_rule_fixed_response_message_body_web_content_url_regex,
                value.fixed_response.message_body.web_content.url
              ))
            )
          )
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Load Balancers, donde se indican los Listeners, se ha proporcionado un valor incorrecto en la propiedad listeners[*].rules[*].actions[*].fixed_response.message_body.web_content.url . La string debe tener el formato de una URL, y comenzar por http:// ó https:// ."
    }
  }
}

resource "null_resource" "pre_check_load_balancer_listener_rules_fixed_response_message_body_web_content_request_method_value" {
  depends_on = [ 
    null_resource.pre_check_load_balancer_listener_rules_fixed_response_message_body_web_content_url_regex
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in local.__load_balancer_listeners_fixed_response_actions_map : 
          false 
          if (
            (
              value.fixed_response.message_body.web_content != null
            ) && (              
              value.fixed_response.message_body.web_content.request_options != null
            ) && (              
              value.fixed_response.message_body.web_content.request_options.method != null
            ) && (
              ! contains(
                local.load_balancer_listener_rule_fixed_response_message_body_web_content_request_method_allowed_values,
                value.fixed_response.message_body.web_content.request_options.method
              )
            )
          )
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Load Balancers, donde se indican los Listeners, se ha proporcionado un valor incorrecto en la propiedad listeners[*].rules[*].actions[*].fixed_response.message_body.web_content.request_options.method . La string debe tener uno de los siguientes valores: ${join(",", local.load_balancer_listener_rule_fixed_response_message_body_web_content_request_method_allowed_values)} ."
    }
  }
}

resource "null_resource" "pre_check_load_balancer_listener_rules_fixed_response_message_body_web_content_status_codes_accepted_value" {
  depends_on = [ 
    null_resource.pre_check_load_balancer_listener_rules_fixed_response_message_body_web_content_request_method_value
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in local.__load_balancer_listeners_fixed_response_actions_map : 
          [
            for i in value.fixed_response.message_body.web_content.status_codes_accepted : 
            false 
            if (
              (
                substr(tostring(i), 0, 1) != "2"
              ) || (
                length(tostring(i)) != 3
              )
            )
          ]
          if (
            (
              value.fixed_response.message_body.web_content != null
            ) && (              
              value.fixed_response.message_body.web_content.status_codes_accepted != null
            )
          )
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Load Balancers, donde se indican los Listeners, se ha proporcionado un valor incorrecto en la propiedad listeners[*].rules[*].actions[*].fixed_response.message_body.web_content.status_codes_accepted . Debe ser un list de números que empiecen por 2 ."
    }
  }
}

resource "null_resource" "pre_check_load_balancer_listener_rules_fixed_response_message_body_web_content_https_options_only_when_secure_url" {
  depends_on = [ 
    null_resource.pre_check_load_balancer_listener_rules_fixed_response_message_body_web_content_status_codes_accepted_value
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in local.__load_balancer_listeners_fixed_response_actions_map : 
          false
          if (
            (
              can(regex(
                "^http://",
                value.fixed_response.message_body.web_content.url
              ))
            ) && (
              value.fixed_response.message_body.web_content.https_options != null
            )
          )
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Load Balancers, donde se indican los Listeners, se ha proporcionado una configuración incorrecta en listeners[*].rules[*].actions[*].fixed_response.message_body.web_content . El bloque https_options solamente puede tener valor cuando la url indicada comienza por https:// ."
    }
  }
}

resource "null_resource" "pre_check_load_balancer_listener_rules_fixed_response_message_body_local_file_is_readable" {
  depends_on = [ 
    null_resource.pre_check_load_balancer_listener_rules_fixed_response_message_body_web_content_https_options_only_when_secure_url
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in local.load_balancer_listener_fixed_response_actions_map_pre : 
          false 
          if (
            (
              value.fixed_response.message_body.local_file != null
            ) && (
              (
                ! fileexists(
                  value.fixed_response.message_body.local_file
                )
              ) || (
                ! can(file(
                  value.fixed_response.message_body.local_file
                ))
              )
            )
          )
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Load Balancers, donde se indican los Listeners, se ha proporcionado un valor incorrecto en listeners[*].rules[*].actions[*].fixed_response.message_body.local_file . La ruta proporcionada es incorrecta, o bien no existe, o bien el usuario con que se ejecuta el módulo no tiene permiso de lectura sobre el archivo."
    }
  }
}

resource "null_resource" "pre_check_load_balancer_listener_rules_fixed_response_status_code_value" {
  depends_on = [ 
    null_resource.pre_check_load_balancer_listener_rules_fixed_response_message_body_local_file_is_readable
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in local.__load_balancer_listeners_fixed_response_actions_map : 
          false
          if (
            (
              length(tostring(value.fixed_response.status_code)) != 3
            ) || (
              length([
                for i in local.load_balancer_listener_rule_fixed_response_status_code_allowed_http_groups : 
                i 
                if (
                  substr(tostring(value.fixed_response.status_code), 0, 1) != i
                )
              ]) > 2
            )
          )
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Load Balancers, donde se indican los Listeners, se ha proporcionado un valor incorrecto en la propiedad listeners[*].rules[*].actions[*].fixed_response.status_code . Debe ser un número que o bien comience por 2, o bien por 4, o bien por 5."
    }
  }
}

##################################################
# LOAD BALANCER - LISTENERS - RULES - REDIRECT
##################################################

resource "null_resource" "pre_check_load_balancer_listener_rules_redirect_status_code_value" {
  depends_on = [ 
    null_resource.pre_check_load_balancer_listener_rules_fixed_response_status_code_value
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in local.__load_balancer_listeners_redirect_actions_map : 
          false 
          if (
            ! contains(
              local.load_balancer_listener_rule_redirect_status_code_allowed_values,
              value.redirect.status_code
            )
          )
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Load Balancers, donde se indican los Listeners, se ha dado algún valor incorrecto a listeners[*].rules[*].actions[*].redirect.status_code . Los valores permitidos son: ${join(",", local.load_balancer_listener_rule_redirect_status_code_allowed_values)} ."
    }
  }
}

resource "null_resource" "pre_check_load_balancer_listener_rules_redirect_path_regex" {
  depends_on = [ 
    null_resource.pre_check_load_balancer_listener_rules_redirect_status_code_value
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in local.__load_balancer_listeners_redirect_actions_map : 
          false 
          if (
            ! can(regex(
              local.load_balancer_listener_rule_redirect_path_regex,
              value.redirect.path
            ))
          )
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Load Balancers, donde se indican los Listeners, se ha dado algún valor incorrecto a listeners[*].rules[*].actions[*].redirect.path . Debe ser una string que comience por / ."
    }
  }
}

resource "null_resource" "pre_check_load_balancer_listener_rules_redirect_port_value" {
  depends_on = [ 
    null_resource.pre_check_load_balancer_listener_rules_redirect_path_regex
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in local.__load_balancer_listeners_redirect_actions_map : 
          false 
          if (
            (
              value.redirect.port != "#{port}"
            ) && (
              can(tonumber(value.redirect.port)) ?
                (
                  (
                    tonumber(value.redirect.port) < 1
                  ) || (
                    tonumber(value.redirect.port) > 65536
                  )
                )
              :
                true
            )
          )
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Load Balancers, donde se indican los Listeners, se ha dado algún valor incorrecto a listeners[*].rules[*].actions[*].redirect.port . Debe ser una string, o bien con el valor #{port} , o bien un número entre 1 y 65536."
    }
  }
}

resource "null_resource" "pre_check_load_balancer_listener_rules_redirect_protocol_value" {
  depends_on = [ 
    null_resource.pre_check_load_balancer_listener_rules_redirect_port_value
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in local.__load_balancer_listeners_redirect_actions_map : 
          false 
          if (
            ! contains(
              local.load_balancer_listener_rule_redirect_protocol_allowed_values,
              value.redirect.protocol
            )
          )
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Load Balancers, donde se indican los Listeners, se ha dado algún valor incorrecto a listeners[*].rules[*].actions[*].redirect.protocol . Los valores permitidos son: ${join(",", local.load_balancer_listener_rule_redirect_protocol_allowed_values)} ."
    }
  }
}

##################################################
# LOAD BALANCER - LISTENERS - RULES - AUTHENTICATE OIDC
################################################## 

resource "null_resource" "pre_check_load_balancer_listener_rules_authenticate_oidc_required_listener_protocol" {
  depends_on = [ 
    null_resource.pre_check_load_balancer_listener_rules_redirect_protocol_value
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in local.__load_balancer_listeners_authenticate_oidc_actions_map : 
          false 
          if (
            ! contains(
              local.load_balancer_listener_rule_authenticate_oidc_protocol_required_values,
              local.__load_balancer_listeners_map[value.listener_complete_name].protocol
            )
          )
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Load Balancers, donde se indican los Listeners, se ha declarado una acción de tipo authenticate-oidc , en listeners[*].rules[*].actions[*].authenticate_oidc , pero el Listener al que pertenece no tiene uno de los protocolos requeridos para poder utilizar dicho tipo de acción: ${join(",", local.load_balancer_listener_rule_authenticate_oidc_protocol_required_values)} ."
    }
  }
}

resource "null_resource" "pre_check_load_balancer_listener_rules_authenticate_oidc_authorization_endpoint_value" {
  depends_on = [ 
    null_resource.pre_check_load_balancer_listener_rules_authenticate_oidc_required_listener_protocol
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in local.__load_balancer_listeners_authenticate_oidc_actions_map : 
          false 
          if (
            ! can(regex(
              local.load_balancer_listener_rule_authenticate_oidc_secure_url_regex,
              value.authenticate_oidc.authorization_endpoint
            ))
          )
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Load Balancers, donde se indican los Listeners, se ha dado algún valor incorrecto a listeners[*].rules[*].actions[*].authenticate_oidc.authorization_endpoint . Debe tener el formato de una URL con https:// ."
    }
  }
}

resource "null_resource" "pre_check_load_balancer_listener_rules_authenticate_oidc_issuer_value" {
  depends_on = [ 
    null_resource.pre_check_load_balancer_listener_rules_authenticate_oidc_authorization_endpoint_value
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in local.__load_balancer_listeners_authenticate_oidc_actions_map : 
          false 
          if (
            ! can(regex(
              local.load_balancer_listener_rule_authenticate_oidc_secure_url_regex,
              value.authenticate_oidc.issuer
            ))
          )
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Load Balancers, donde se indican los Listeners, se ha dado algún valor incorrecto a listeners[*].rules[*].actions[*].authenticate_oidc.issuer . Debe tener el formato de una URL con https:// ."
    }
  }
}

resource "null_resource" "pre_check_load_balancer_listener_rules_authenticate_oidc_token_endpoint_value" {
  depends_on = [ 
    null_resource.pre_check_load_balancer_listener_rules_authenticate_oidc_issuer_value
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in local.__load_balancer_listeners_authenticate_oidc_actions_map : 
          false 
          if (
            ! can(regex(
              local.load_balancer_listener_rule_authenticate_oidc_secure_url_regex,
              value.authenticate_oidc.token_endpoint
            ))
          )
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Load Balancers, donde se indican los Listeners, se ha dado algún valor incorrecto a listeners[*].rules[*].actions[*].authenticate_oidc.token_endpoint . Debe tener el formato de una URL con https:// ."
    }
  }
}

resource "null_resource" "pre_check_load_balancer_listener_rules_authenticate_oidc_user_info_endpoint_value" {
  depends_on = [ 
    null_resource.pre_check_load_balancer_listener_rules_authenticate_oidc_token_endpoint_value
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in local.__load_balancer_listeners_authenticate_oidc_actions_map : 
          false 
          if (
            ! can(regex(
              local.load_balancer_listener_rule_authenticate_oidc_secure_url_regex,
              value.authenticate_oidc.user_info_endpoint
            ))
          )
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Load Balancers, donde se indican los Listeners, se ha dado algún valor incorrecto a listeners[*].rules[*].actions[*].authenticate_oidc.user_info_endpoint . Debe tener el formato de una URL con https:// ."
    }
  }
}

resource "null_resource" "pre_check_load_balancer_listener_rules_authenticate_oidc_on_unauthenticated_request_value" {
  depends_on = [ 
    null_resource.pre_check_load_balancer_listener_rules_authenticate_oidc_user_info_endpoint_value
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in local.__load_balancer_listeners_authenticate_oidc_actions_map : 
          false 
          if (
            ! contains(
              local.load_balancer_listener_rule_authenticate_oidc_on_unauthenticated_request_allowed_values,
              value.authenticate_oidc.on_unauthenticated_request
            )
          )
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Load Balancers, donde se indican los Listeners, se ha dado algún valor incorrecto a listeners[*].rules[*].actions[*].authenticate_oidc.on_unauthenticated_request . Debe tener uno de los siguientes valores: ${join(",", local.load_balancer_listener_rule_authenticate_oidc_on_unauthenticated_request_allowed_values)} ."
    }
  }
}

##################################################
# LOAD BALANCER - LISTENERS - RULES - JWT VALIDATION
##################################################

resource "null_resource" "pre_check_load_balancer_listener_rules_jwt_validation_required_listener_protocol" {
  depends_on = [ 
    null_resource.pre_check_load_balancer_listener_rules_authenticate_oidc_on_unauthenticated_request_value
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in local.__load_balancer_listeners_jwt_validation_actions_map : 
          false 
          if (
            ! contains(
              local.load_balancer_listener_rule_jwt_validation_protocol_required_values,
              local.__load_balancer_listeners_map[value.listener_complete_name].protocol
            )
          )
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Load Balancers, donde se indican los Listeners, se ha declarado una acción de tipo jwt-validation , en listeners[*].rules[*].actions[*].jwt_validation , pero el Listener al que pertenece no tiene uno de los protocolos requeridos para poder utilizar dicho tipo de acción: ${join(",", local.load_balancer_listener_rule_jwt_validation_protocol_required_values)} ."
    }
  }
}

resource "null_resource" "pre_check_load_balancer_listener_rules_jwt_validation_issuer_value" {
  depends_on = [ 
    null_resource.pre_check_load_balancer_listener_rules_jwt_validation_required_listener_protocol
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in local.__load_balancer_listeners_jwt_validation_actions_map : 
          false 
          if (
            ! can(regex(
              local.load_balancer_listener_rule_jwt_validation_secure_url_regex,
              value.jwt_validation.issuer
            ))
          )
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Load Balancers, donde se indican los Listeners, se ha dado algún valor incorrecto a listeners[*].rules[*].actions[*].jwt_validation.issuer . Debe tener el formato de una URL con https:// ."
    }
  }
}

resource "null_resource" "pre_check_load_balancer_listener_rules_jwt_validation_jwks_endpoint_value" {
  depends_on = [ 
    null_resource.pre_check_load_balancer_listener_rules_jwt_validation_issuer_value
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in local.__load_balancer_listeners_jwt_validation_actions_map : 
          false 
          if (
            ! can(regex(
              local.load_balancer_listener_rule_jwt_validation_secure_url_regex,
              value.jwt_validation.jwks_endpoint
            ))
          )
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Load Balancers, donde se indican los Listeners, se ha dado algún valor incorrecto a listeners[*].rules[*].actions[*].jwt_validation.jwks_endpoint . Debe tener el formato de una URL con https:// ."
    }
  }
}

resource "null_resource" "pre_check_load_balancer_listener_rules_jwt_validation_claim_name_value" {
  depends_on = [ 
    null_resource.pre_check_load_balancer_listener_rules_jwt_validation_jwks_endpoint_value
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in local.__load_balancer_listeners_jwt_validation_actions_map : 
          [
            for i in value.jwt_validation.claims :
            false
            if (
              contains(
                local.load_balancer_listener_rule_jwt_validation_claim_name_unallowed_values,
                i.name
              )
            )
          ]
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Load Balancers, donde se indican los Listeners, se ha dado algún valor incorrecto a listeners[*].rules[*].actions[*].jwt_validation.claims[*].name . No debe tener uno de los siguientes valores: ${join(",", local.load_balancer_listener_rule_jwt_validation_claim_name_unallowed_values)} ."
    }
  }
}

resource "null_resource" "pre_check_load_balancer_listener_rules_jwt_validation_claim_values_length" {
  depends_on = [ 
    null_resource.pre_check_load_balancer_listener_rules_jwt_validation_claim_name_value
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in local.__load_balancer_listeners_jwt_validation_actions_map : 
          [
            for i in value.jwt_validation.claims :
            false
            if (
              length(i.values) < 1
            )
          ]
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Load Balancers, donde se indican los Listeners, se ha dado algún valor incorrecto a listeners[*].rules[*].actions[*].jwt_validation.claims[*].values . Debe ser un array con al menos una posición."
    }
  }
}

resource "null_resource" "pre_check_load_balancer_listener_rules_jwt_validation_claim_values_value" {
  depends_on = [ 
    null_resource.pre_check_load_balancer_listener_rules_jwt_validation_claim_values_length
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in local.__load_balancer_listeners_jwt_validation_actions_map : 
          [
            for i in value.jwt_validation.claims :
            false
            if (
              contains(
                [
                  for j in i.values :
                  true 
                  if (
                    can(regex(
                      local.load_balancer_listener_rule_jwt_validation_claim_values_regex,
                      j
                    ))
                  )
                ],
                true
              )
            )
          ]
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Load Balancers, donde se indican los Listeners, se ha dado algún valor incorrecto a listeners[*].rules[*].actions[*].jwt_validation.claims[*].values . Las posiciones del array no deben tener espacios."
    }
  }
}

##################################################
# LOAD BALANCER - LISTENERS - RULES - CONDITION
##################################################

resource "null_resource" "pre_check_load_balancer_listener_rules_condition_type_not_null_on_non_default_rules_nlb" {
  depends_on = [ 
    null_resource.pre_check_load_balancer_listener_rules_jwt_validation_claim_values_value
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in local.__load_balancer_listener_rules_nlb_map : 
          false 
          if (
            (
              ! value.is_default
            ) && (
              value.conditions != null
            ) && (
              length(
                [
                  for i in local.load_balancer_listener_rule_condition_nlb_allowed_types :
                  true 
                  if (
                    value.conditions[i] != null
                  )
                ]
              ) < 1
            )
          )
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Network Load Balancers, donde se indican los Listeners, se ha dado algún valor incorrecto a listeners[*].rules[*].conditions . Las condiciones para reglas que no sean la por defecto, deben dar valor a al menos uno de los tipos de condición permitidos por NLBs: ${join(",", local.load_balancer_listener_rule_condition_nlb_allowed_types)} ."
    }
  }
}

resource "null_resource" "pre_check_load_balancer_listener_rules_condition_types_allowed_nlb" {
  depends_on = [ 
    null_resource.pre_check_load_balancer_listener_rules_condition_type_not_null_on_non_default_rules_nlb
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in local.__load_balancer_listener_rules_nlb_map : 
          false 
          if (
            (
              ! value.is_default
            ) && (
              value.conditions != null
            ) && (
              length(
                [
                  for i in local.load_balancer_listener_rule_condition_nlb_unallowed_types :
                  true 
                  if (
                    value.conditions[i] != null
                  )
                ]              
              ) > 0
            )
          )
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Network Load Balancers, donde se indican los Listeners, se ha dado algún valor incorrecto a listeners[*].rules[*].conditions . Se ha dado valor a tipos de condiciones que no están permitidos por los NLBs: ${join(",", local.load_balancer_listener_rule_condition_nlb_unallowed_types)} ."
    }
  }
}

resource "null_resource" "pre_check_load_balancer_listener_rules_condition_type_not_null_on_non_default_rules_alb" {
  depends_on = [ 
    null_resource.pre_check_load_balancer_listener_rules_condition_types_allowed_nlb
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in local.__load_balancer_listener_rules_alb_map : 
          false 
          if (
            (
              ! value.is_default
            ) && (
              value.conditions != null
            ) && (
              length(
                [
                  for i in local.load_balancer_listener_rule_condition_alb_allowed_types :
                  true 
                  if (
                    value.conditions[i] != null
                  )
                ]
              ) < 1
            )
          )
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Application Load Balancers, donde se indican los Listeners, se ha dado algún valor incorrecto a listeners[*].rules[*].conditions . Las condiciones para reglas que no sean la por defecto, deben dar valor a al menos uno de los tipos de condición permitidos por ALBs: ${join(",", local.load_balancer_listener_rule_condition_alb_allowed_types)} ."
    }
  }
}

resource "null_resource" "pre_check_load_balancer_listener_rules_condition_source_ip_min_length" {
  depends_on = [ 
    null_resource.pre_check_load_balancer_listener_rules_condition_type_not_null_on_non_default_rules_alb
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in local.__load_balancer_listener_rules_map : 
          false 
          if (
            (
              value.conditions != null
            ) && (
              value.conditions.source_ip != null
            ) && (
              length(value.conditions.source_ip) < 1 
            )            
          )
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Load Balancers, donde se indican los Listeners, se ha dado algún valor incorrecto a listeners[*].rules.conditions.source_ip . Este tipo de condición, si se le da valor, debe tener al menos una posición."
    }
  }
}

resource "null_resource" "pre_check_load_balancer_listener_rules_condition_types_allowed_alb" {
  depends_on = [ 
    null_resource.pre_check_load_balancer_listener_rules_condition_source_ip_min_length
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in local.__load_balancer_listener_rules_alb_map : 
          false 
          if (
            (
              ! value.is_default
            ) && (
              value.conditions != null
            ) && (
              length(
                [
                  for i in local.load_balancer_listener_rule_condition_alb_unallowed_types :
                  true 
                  if (
                    value.conditions[i] != null
                  )
                ]
              ) > 0
            )
          )
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Application Load Balancers, donde se indican los Listeners, se ha dado algún valor incorrecto a listeners[*].rules[*].conditions . Se ha dado valor a tipos de condiciones que no están permitidos por los ALBs: ${join(",", local.load_balancer_listener_rule_condition_alb_unallowed_types)} ."
    }
  }
}

resource "null_resource" "pre_check_load_balancer_listener_rules_condition_host_header_only_on_alb" {
  depends_on = [ 
    null_resource.pre_check_load_balancer_listener_rules_condition_type_not_null_on_non_default_rules_alb
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in local.__load_balancer_listener_rules_nlb_map : 
          false 
          if (
            (
              value.conditions != null
            ) && (
              value.conditions.host_header != null
            )
          )
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Network Load Balancers, donde se indican los Listeners, se ha dado algún valor incorrecto a listeners[*].rules.conditions . Las condiciones para reglas asociadas a Listeners de NLBs no pueden ser de tipo host_header ."
    }
  }
}

resource "null_resource" "pre_check_load_balancer_listener_rules_condition_host_header_regex_conflicts_with_values" {
  depends_on = [ 
    null_resource.pre_check_load_balancer_listener_rules_condition_host_header_only_on_alb
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in local.__load_balancer_listener_rules_alb_map : 
          false 
          if (
            (
              value.conditions != null
            ) && (
              value.conditions.host_header != null
            ) && (
              length([
                for i in local.load_balancer_listener_rule_condition_host_header_conflict_values :
                true
                if (
                  value.conditions.host_header[i] != null
                )
              ]) != 1 
            )            
          )
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Application Load Balancers, donde se indican los Listeners, se ha dado algún valor incorrecto a listeners[*].rules.conditions.host_header . Este tipo de condición debe tener solamente uno de los siguientes atributos indicados: ${join(",", local.load_balancer_listener_rule_condition_host_header_conflict_values)} ."
    }
  }
}

resource "null_resource" "pre_check_load_balancer_listener_rules_condition_host_header_regex_min_length" {
  depends_on = [ 
    null_resource.pre_check_load_balancer_listener_rules_condition_host_header_regex_conflicts_with_values
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in local.__load_balancer_listener_rules_alb_map : 
          false 
          if (
            (
              value.conditions != null
            ) && (
              value.conditions.host_header != null
            ) && (
              value.conditions.host_header.regex != null
            ) && (
              length(value.conditions.host_header.regex) < 1
            )
          )
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Application Load Balancers, donde se indican los Listeners, se ha dado algún valor incorrecto a listeners[*].rules.conditions.host_header.regex . Esta propiedad es un array de strings que, si recibe valor, debe tener al menos un aposición."
    }
  }
}

resource "null_resource" "pre_check_load_balancer_listener_rules_condition_host_header_regex_not_duplicates" {
  depends_on = [ 
    null_resource.pre_check_load_balancer_listener_rules_condition_host_header_regex_min_length
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in local.__load_balancer_listener_rules_alb_map : 
          false 
          if (
            (
              value.conditions != null
            ) && (
              value.conditions.host_header != null
            ) && (
              value.conditions.host_header.regex != null
            ) && (
              length(value.conditions.host_header.regex) != length(toset(value.conditions.host_header.regex))
            )
          )
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Application Load Balancers, donde se indican los Listeners, se ha dado algún valor incorrecto a listeners[*].rules.conditions.host_header.regex . Esta propiedad es un array de strings donde no debe haber valores duplicados."
    }
  }
}

resource "null_resource" "pre_check_load_balancer_listener_rules_condition_host_header_values_min_length" {
  depends_on = [ 
    null_resource.pre_check_load_balancer_listener_rules_condition_host_header_regex_not_duplicates
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in local.__load_balancer_listener_rules_alb_map : 
          false 
          if (
            (
              value.conditions != null
            ) && (
              value.conditions.host_header != null
            ) && (
              value.conditions.host_header.values != null
            ) && (
              length(value.conditions.host_header.values) < 1
            )
          )
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Application Load Balancers, donde se indican los Listeners, se ha dado algún valor incorrecto a listeners[*].rules.conditions.host_header.values . Esta propiedad es un array de strings que, si recibe valor, debe tener al menos una posicion."
    }
  }
}

resource "null_resource" "pre_check_load_balancer_listener_rules_condition_host_header_values_not_duplicates" {
  depends_on = [ 
    null_resource.pre_check_load_balancer_listener_rules_condition_host_header_values_min_length
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in local.__load_balancer_listener_rules_alb_map : 
          false 
          if (
            (
              value.conditions != null
            ) && (
              value.conditions.host_header != null
            ) && (
              value.conditions.host_header.values != null
            ) && (
              length(value.conditions.host_header.values) != length(toset(value.conditions.host_header.values))
            )
          )
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Application Load Balancers, donde se indican los Listeners, se ha dado algún valor incorrecto a listeners[*].rules.conditions.host_header.values . Esta propiedad es un array de strings donde no debe haber valores duplicados."
    }
  }
}

resource "null_resource" "pre_check_load_balancer_listener_rules_condition_http_header_only_on_alb" {
  depends_on = [ 
    null_resource.pre_check_load_balancer_listener_rules_condition_host_header_values_not_duplicates
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in local.__load_balancer_listener_rules_nlb_map : 
          false 
          if (
            (
              value.conditions != null
            ) && (
              value.conditions.http_header != null
            )
          )
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Network Load Balancers, donde se indican los Listeners, se ha dado algún valor incorrecto a listeners[*].rules.conditions . Las condiciones para reglas asociadas a Listeners de NLBs no pueden ser de tipo http_header ."
    }
  }
}

resource "null_resource" "pre_check_load_balancer_listener_rules_condition_http_header_min_length" {
  depends_on = [ 
    null_resource.pre_check_load_balancer_listener_rules_condition_http_header_only_on_alb
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in local.__load_balancer_listener_rules_alb_map : 
          false 
          if (
            (
              value.conditions != null
            ) && (
              value.conditions.http_header != null
            ) && (
              length(value.conditions.http_header) < 1
            )
          )
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Application Load Balancers, donde se indican los Listeners, se ha dado algún valor incorrecto a listeners[*].rules.conditions.http_header . Este tipo de condición se expresa como un array de objetos, que si se le da valor, debe tener al menos una posición."
    }
  }
}

resource "null_resource" "pre_check_load_balancer_listener_rules_condition_http_header_regex_conflicts_with_values" {
  depends_on = [ 
    null_resource.pre_check_load_balancer_listener_rules_condition_http_header_min_length
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in local.__load_balancer_listener_rules_alb_map : 
          false 
          if (
            (
              value.conditions != null
            ) && (
              value.conditions.http_header != null
            ) && (
              contains(
                [
                  for i in value.conditions.http_header :
                  false
                  if (
                    length(
                      [
                        for j in local.load_balancer_listener_rule_condition_http_header_conflict_values :
                        true
                        if (
                          i[j] != null
                        )
                      ]
                    ) != 1
                  )
                ],
                false
              )
            )
          )
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Application Load Balancers, donde se indican los Listeners, se ha dado algún valor incorrecto a listeners[*].rules.conditions.http_header . Este tipo de condición debe tener en cada una de sus posiciones solamente uno de los siguientes atributos indicados: ${join(",", local.load_balancer_listener_rule_condition_http_header_conflict_values)} ."
    }
  }
}

resource "null_resource" "pre_check_load_balancer_listener_rules_condition_http_header_regex_min_length" {
  depends_on = [ 
    null_resource.pre_check_load_balancer_listener_rules_condition_http_header_regex_conflicts_with_values
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in local.__load_balancer_listener_rules_alb_map : 
          false 
          if (
            (
              value.conditions != null
            ) && (
              value.conditions.http_header != null
            ) && (
              contains(
                [
                  for i in value.conditions.http_header :
                  false
                  if (
                    (
                      i.regex != null 
                    ) && (
                      length(i.regex) < 1
                    )                    
                  )
                ],
                false
              )
            )
          )
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Application Load Balancers, donde se indican los Listeners, se ha dado algún valor incorrecto a listeners[*].rules.conditions.http_header.regex . Esta propiedad es un array de strings que, si recibe valor, debe tener al menos un aposición."
    }
  }
}

resource "null_resource" "pre_check_load_balancer_listener_rules_condition_http_header_regex_not_duplicates" {
  depends_on = [ 
    null_resource.pre_check_load_balancer_listener_rules_condition_http_header_regex_min_length
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in local.__load_balancer_listener_rules_alb_map : 
          false 
          if (
            (
              value.conditions != null
            ) && (
              value.conditions.http_header != null
            ) && (
              contains(
                [
                  for i in value.conditions.http_header :
                  false
                  if (
                    (
                      i.regex != null
                    ) && (
                      length(i.regex) != length(toset(i.regex))
                    )                    
                  )
                ],
                false
              )
            )
          )
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Application Load Balancers, donde se indican los Listeners, se ha dado algún valor incorrecto a listeners[*].rules.conditions.http_header.regex . Esta propiedad es un array de strings donde no debe haber valores duplicados."
    }
  }
}

resource "null_resource" "pre_check_load_balancer_listener_rules_condition_http_header_values_min_length" {
  depends_on = [ 
    null_resource.pre_check_load_balancer_listener_rules_condition_http_header_regex_not_duplicates
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in local.__load_balancer_listener_rules_alb_map : 
          false 
          if (
            (
              value.conditions != null
            ) && (
              value.conditions.http_header != null
            ) && (
              contains(
                [
                  for i in value.conditions.http_header :
                  false
                  if (
                    (
                      i.values != null
                    ) && (
                      length(i.values) < 1
                    )
                  )
                ],
                false
              )
            )
          )
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Application Load Balancers, donde se indican los Listeners, se ha dado algún valor incorrecto a listeners[*].rules.conditions.http_header.values . Esta propiedad es un array de strings que, si recibe valor, debe tener al menos una posicion."
    }
  }
}

resource "null_resource" "pre_check_load_balancer_listener_rules_condition_http_header_values_not_duplicates" {
  depends_on = [ 
    null_resource.pre_check_load_balancer_listener_rules_condition_http_header_values_min_length
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in local.__load_balancer_listener_rules_alb_map : 
          false 
          if (
            (
              value.conditions != null
            ) && (
              value.conditions.http_header != null
            ) && (
              contains(
                [
                  for i in value.conditions.http_header :
                  false
                  if (
                    (
                      i.values != null
                    ) && (
                      length(i.values) != length(toset(i.values))
                    )
                  )
                ],
                false
              )
            )
          )
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Application Load Balancers, donde se indican los Listeners, se ha dado algún valor incorrecto a listeners[*].rules.conditions.http_header[*].values . Esta propiedad es un array de strings donde no debe haber valores duplicados."
    }
  }
}

resource "null_resource" "pre_check_load_balancer_listener_rules_condition_path_pattern_only_on_alb" {
  depends_on = [ 
    null_resource.pre_check_load_balancer_listener_rules_condition_http_header_values_not_duplicates
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in local.__load_balancer_listener_rules_nlb_map : 
          false 
          if (
            (
              value.conditions != null
            ) && (
              value.conditions.path_pattern != null
            )
          )
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Network Load Balancers, donde se indican los Listeners, se ha dado algún valor incorrecto a listeners[*].rules.conditions . Las condiciones para reglas asociadas a Listeners de NLBs no pueden ser de tipo path_pattern ."
    }
  }
}

resource "null_resource" "pre_check_load_balancer_listener_rules_condition_path_pattern_regex_conflicts_with_values" {
  depends_on = [ 
    null_resource.pre_check_load_balancer_listener_rules_condition_path_pattern_only_on_alb
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in local.__load_balancer_listener_rules_alb_map : 
          false 
          if (
            (
              value.conditions != null
            ) && (
              value.conditions.path_pattern != null
            ) && (
              length([
                for i in local.load_balancer_listener_rule_condition_path_pattern_conflict_values :
                true
                if (
                  value.conditions.path_pattern[i] != null
                )
              ]) != 1 
            )            
          )
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Application Load Balancers, donde se indican los Listeners, se ha dado algún valor incorrecto a listeners[*].rules.conditions.path_pattern . Este tipo de condición debe tener solamente uno de los siguientes atributos indicados: ${join(",", local.load_balancer_listener_rule_condition_path_pattern_conflict_values)} ."
    }
  }
}

resource "null_resource" "pre_check_load_balancer_listener_rules_condition_path_pattern_regex_min_length" {
  depends_on = [ 
    null_resource.pre_check_load_balancer_listener_rules_condition_path_pattern_regex_conflicts_with_values
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in local.__load_balancer_listener_rules_alb_map : 
          false 
          if (
            (
              value.conditions != null
            ) && (
              value.conditions.path_pattern != null
            ) && (
              value.conditions.path_pattern.regex != null
            ) && (
              length(value.conditions.path_pattern.regex) < 1
            )
          )
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Application Load Balancers, donde se indican los Listeners, se ha dado algún valor incorrecto a listeners[*].rules.conditions.path_pattern.regex . Esta propiedad es un array de strings que, si recibe valor, debe tener al menos un aposición."
    }
  }
}

resource "null_resource" "pre_check_load_balancer_listener_rules_condition_path_pattern_regex_not_duplicates" {
  depends_on = [ 
    null_resource.pre_check_load_balancer_listener_rules_condition_path_pattern_regex_min_length
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in local.__load_balancer_listener_rules_alb_map : 
          false 
          if (
            (
              value.conditions != null
            ) && (
              value.conditions.path_pattern != null
            ) && (
              value.conditions.path_pattern.regex != null
            ) && (
              length(value.conditions.path_pattern.regex) != length(toset(value.conditions.path_pattern.regex))
            )
          )
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Application Load Balancers, donde se indican los Listeners, se ha dado algún valor incorrecto a listeners[*].rules.conditions.path_pattern.regex . Esta propiedad es un array de strings donde no debe haber valores duplicados."
    }
  }
}

resource "null_resource" "pre_check_load_balancer_listener_rules_condition_path_pattern_values_min_length" {
  depends_on = [ 
    null_resource.pre_check_load_balancer_listener_rules_condition_path_pattern_regex_not_duplicates
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in local.__load_balancer_listener_rules_alb_map : 
          false 
          if (
            (
              value.conditions != null
            ) && (
              value.conditions.path_pattern != null
            ) && (
              value.conditions.path_pattern.values != null
            ) && (
              length(value.conditions.path_pattern.values) < 1
            )
          )
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Application Load Balancers, donde se indican los Listeners, se ha dado algún valor incorrecto a listeners[*].rules.conditions.http_header.values . Esta propiedad es un array de strings que, si recibe valor, debe tener al menos una posicion."
    }
  }
}

resource "null_resource" "pre_check_load_balancer_listener_rules_condition_path_pattern_values_not_duplicates" {
  depends_on = [ 
    null_resource.pre_check_load_balancer_listener_rules_condition_path_pattern_values_min_length
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in local.__load_balancer_listener_rules_alb_map : 
          false 
          if (
            (
              value.conditions != null
            ) && (
              value.conditions.path_pattern != null
            ) && (
              value.conditions.path_pattern.values != null
            ) && (
              length(value.conditions.path_pattern.values) != length(toset(value.conditions.path_pattern.values))
            )
          )
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Application Load Balancers, donde se indican los Listeners, se ha dado algún valor incorrecto a listeners[*].rules.conditions.path_pattern.values . Esta propiedad es un array de strings donde no debe haber valores duplicados."
    }
  }
}

resource "null_resource" "pre_check_load_balancer_listener_rules_condition_query_string_only_on_alb" {
  depends_on = [ 
    null_resource.pre_check_load_balancer_listener_rules_condition_path_pattern_values_not_duplicates
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in local.__load_balancer_listener_rules_nlb_map : 
          false 
          if (
            (
              value.conditions != null
            ) && (
              value.conditions.query_string != null
            )
          )
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Network Load Balancers, donde se indican los Listeners, se ha dado algún valor incorrecto a listeners[*].rules.conditions . Las condiciones para reglas asociadas a Listeners de NLBs no pueden ser de tipo query_string ."
    }
  }
}

##################################################
# LOAD BALANCER - LISTENERS - RULES - TRANSFORM
##################################################

resource "null_resource" "pre_check_load_balancer_listener_rules_transform_only_on_alb" {
  depends_on = [ 
    null_resource.pre_check_load_balancer_listener_rules_condition_query_string_only_on_alb
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in local.__load_balancer_listener_rules_nlb_map : 
          false 
          if (
            value.transform != null
          )
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Network Load Balancers, donde se indican los Listeners, se ha dado algún valor incorrecto a listeners[*].rules . Las reglas asociadas a Listeners de NLBs no pueden tener declarado el bloque transform , ya que es exclusivo para ALBs ."
    }
  }
}

resource "null_resource" "pre_check_load_balancer_listener_rules_transform_host_header_rewrite_regex_value" {
  depends_on = [ 
    null_resource.pre_check_load_balancer_listener_rules_transform_only_on_alb
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in local.__load_balancer_listener_rules_alb_map : 
          false 
          if (
            (
              value.transform != null
            ) && (
              value.transform.host_header_rewrite != null
            ) && (
              (
                length(value.transform.host_header_rewrite.regex) < 1
              ) || (
                length(value.transform.host_header_rewrite.regex) > 1024
              )
            )
          )
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Application Load Balancers, donde se indican los Listeners, se ha dado algún valor incorrecto a listeners[*].rules.transform.host_header_rewrite.regex . Debe tener una longitud entre 1 y 1024."
    }
  }
}

resource "null_resource" "pre_check_load_balancer_listener_rules_transform_host_header_rewrite_replace_value" {
  depends_on = [ 
    null_resource.pre_check_load_balancer_listener_rules_transform_host_header_rewrite_regex_value
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in local.__load_balancer_listener_rules_alb_map : 
          false 
          if (
            (
              value.transform != null
            ) && (
              value.transform.host_header_rewrite != null
            ) && (
              length(value.transform.host_header_rewrite.replace) > 1024
            )
          )
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Application Load Balancers, donde se indican los Listeners, se ha dado algún valor incorrecto a listeners[*].rules.transform.host_header_rewrite.replace . Debe tener una longitud entre 0 y 1024."
    }
  }
}

resource "null_resource" "pre_check_load_balancer_listener_rules_transform_url_rewrite_regex_value" {
  depends_on = [ 
    null_resource.pre_check_load_balancer_listener_rules_transform_host_header_rewrite_replace_value
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in local.__load_balancer_listener_rules_alb_map : 
          false 
          if (
            (
              value.transform != null
            ) && (
              value.transform.url_rewrite != null
            ) && (
              (
                length(value.transform.url_rewrite.regex) < 1
              ) || (
                length(value.transform.url_rewrite.regex) > 1024
              )
            )
          )
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Application Load Balancers, donde se indican los Listeners, se ha dado algún valor incorrecto a listeners[*].rules.transform.url_rewrite.regex . Debe tener una longitud entre 1 y 1024."
    }
  }
}

resource "null_resource" "pre_check_load_balancer_listener_rules_transform_url_rewrite_replace_value" {
  depends_on = [ 
    null_resource.pre_check_load_balancer_listener_rules_transform_url_rewrite_regex_value
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in local.__load_balancer_listener_rules_alb_map : 
          false 
          if (
            (
              value.transform != null
            ) && (
              value.transform.url_rewrite != null
            ) && (
              length(value.transform.url_rewrite.replace) > 1024
            )
          )
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Application Load Balancers, donde se indican los Listeners, se ha dado algún valor incorrecto a listeners[*].rules.transform.url_rewrite.replace . Debe tener una longitud entre 0 y 1024."
    }
  }
}