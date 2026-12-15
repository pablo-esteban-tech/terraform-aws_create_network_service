locals {
  ##################################################
  # LOAD BALANCER - LISTENERS - OUTPUT
  ##################################################

  # un map donde aparecen todos los listeners asociados a ALBs, y sus objetos devueltos por el proveedor AWS, asi como objetos adicionales, como las reglas añadidas al listener aparte de la de por defecto
  output_application_load_balancer_listeners_map = nonsensitive({
    for key, value in nonsensitive(aws_lb_listener.application_load_balancer_listeners) :
    key => merge(
      value,
      {
        # editamos el objeto default_rule
        default_rule = [
          for i in value.default_action :
          merge(
            i,
            {
              # en cada objeto de accion, se edita authenticate_oidc en caso de que la accion sea de dicho tipo, para eliminar la propiedad client_secret
              authenticate_oidc = (
                length(i.authenticate_oidc) > 0 ?
                  [
                    {
                      authorization_endpoint = i.authenticate_oidc[0].authorization_endpoint
                      issuer = i.authenticate_oidc[0].issuer
                      
                      client_id = i.authenticate_oidc[0].client_id

                      token_endpoint = i.authenticate_oidc[0].token_endpoint
                      user_info_endpoint = i.authenticate_oidc[0].user_info_endpoint

                      authentication_request_extra_params = i.authenticate_oidc[0].authentication_request_extra_params
                    }
                  ]
                :
                  []
              )
            }
          )
        ]        

        # se incluyen las reglas adicionales, ya pulidas
        additional_rules = (
          contains(
            keys(local.output_application_load_balancer_listener_additional_rules_per_listener_map),
            value.tags.listener_complete_name
          ) ? 
            local.output_application_load_balancer_listener_additional_rules_per_listener_map[value.tags.listener_complete_name]
          :
            null
        )
      }
    )
  })

  # valor local de preparacion para output_application_load_balancer_listeners_per_lb_map
  __output_application_load_balancer_listeners_per_lb_map = {
    for key, value in local.output_application_load_balancer_listeners_map :
    "${value.tags.load_balancer_name}" => {
      "${value.tags.listener_name}" = value
    }...
  }

  # map similar a output_application_load_balancer_listeners_map donde los listeners están organizados según el ALB al que pertenecen
  # las claves son los nombres de los ALBs, que apuntan cada una a un map con los nombres simples de los listeners, y éstas apuntan a su objeto representativo
  output_application_load_balancer_listeners_per_lb_map = {
    for key, value in local.__output_application_load_balancer_listeners_per_lb_map :
    key => merge(value...)
  }

  ##################################################
  # LOAD BALANCER - LISTENERS - NLB - OUTPUT
  ##################################################

  # un map donde aparecen todos los listeners asociados a NLBs, y sus objetos devueltos por el proveedor AWS
  output_network_load_balancer_listeners_map = nonsensitive({
    for key, value in nonsensitive(aws_lb_listener.network_load_balancer_listeners) :
    key => merge(
      value,
      {
        # creamos el objeto default_rule
        default_rule = value.default_action
      }
    )
  })

  # valor local de preparacion para output_network_load_balancer_listeners_per_lb_map
  __output_network_load_balancer_listeners_per_lb_map = {
    for key, value in local.output_network_load_balancer_listeners_map :
    "${value.tags.load_balancer_name}" => {
      "${value.tags.listener_name}" = value
    }...
  }

  # map similar a output_network_load_balancer_listeners_map donde los listeners están organizados según el NLB al que pertenecen
  # las claves son los nombres de los NLBs, que apuntan cada una a un map con los nombres simples de los listeners, y éstas apuntan a su objeto representativo
  output_network_load_balancer_listeners_per_lb_map = {
    for key, value in local.__output_network_load_balancer_listeners_per_lb_map :
    key => merge(value...)
  }

  ##################################################
  # LOAD BALANCER - LISTENERS - OUTPUT
  ##################################################

  # un map donde aparecen todos los listeners, y sus objetos devueltos por el proveedor AWS, asi como objetos adicionales, como las reglas añadidas al listener aparte de la de por defecto
  output_load_balancer_listeners_map = merge(
    local.output_network_load_balancer_listeners_map,
    local.output_application_load_balancer_listeners_map
  )

  output_load_balancer_listeners_per_lb_map = merge(
    local.output_network_load_balancer_listeners_per_lb_map,
    local.output_application_load_balancer_listeners_per_lb_map
  )

  ##################################################
  # LOAD BALANCER - LISTENERS - RULES - ALB - OUTPUT
  ##################################################

  # un map donde aparecen todas las reglas adicionales de los listeners asociados a ALBs, donde las claves son el nombre completo de cada regla, y apuntan al objeto devuelto por el provider AWS, pulido para eliminar campos de información sensibles
  output_application_load_balancer_listener_additional_rules_map = nonsensitive({
    for key, value in nonsensitive(aws_lb_listener_rule.application_load_balancer_listener_additional_rules) :
    key => merge(
      value,
      {
        action = [
          for i in value.action :
          merge(
            i,
            {
              authenticate_oidc = (
                length(i.authenticate_oidc) > 0 ?
                  [
                    {
                      authorization_endpoint = i.authenticate_oidc[0].authorization_endpoint
                      issuer = i.authenticate_oidc[0].issuer
                      
                      client_id = i.authenticate_oidc[0].client_id

                      token_endpoint = i.authenticate_oidc[0].token_endpoint
                      user_info_endpoint = i.authenticate_oidc[0].user_info_endpoint

                      authentication_request_extra_params = i.authenticate_oidc[0].authentication_request_extra_params
                    }
                  ]
                :
                  []
              )
            }
          )
        ]
      }
    )
  })

  # valor local de preparacion para output_application_load_balancer_listener_additional_rules_per_listener_map
  __output_application_load_balancer_listener_additional_rules_per_listener_map = {
    for key, value in local.output_application_load_balancer_listener_additional_rules_map :
    "${value.tags.listener_complete_name}" => {
      "${value.tags.rule_name}" = value
    }...
  }

  # un map similar a output_application_load_balancer_listener_additional_rules_map, pero las reglas están agrupadas segun el listener al que pertenecen. Es decir, aparecen los nombres completos de los listener como claves, y cada uno apunta a un objeto donde están los nombres simples de sus reglas
  output_application_load_balancer_listener_additional_rules_per_listener_map = {
    for key, value in local.__output_application_load_balancer_listener_additional_rules_per_listener_map :
    key => merge(value...)
  }
}