locals {
  ##################################################
  # LOAD BALANCER - LISTENERS
  ##################################################

  # un map donde se organizan todos los LBs en un map, y dentro tienen un map con los nombres de sus listeners y sus objetos representativos, y se crean propiedades para indicar el LB del que proviene cada listener y si se trata de un NLB o no
  __load_balancer_listeners_per_lb_map = (
    # este valor local depende de que el pre check y los anteriores se hayan completado correctamente
    null_resource.pre_check_load_balancer_listener_rules_one_default_per_listener != null ?
      {
        for key, value in var.load_balancing_config :
        key => {
          for key_list, value_list in value.listeners :
          key_list => merge(
            value_list,
            {
              lb_name = key
              # averiguar si se trata de un NLB o un ALB
              is_nlb = (
                value.application_lb_config != null ?
                  false 
                :
                  true
              )
              listener_name = key_list
              listener_complete_name = join(
                "_",
                [
                  key,
                  key_list
                ]
              )

              rules = {
                for key_rule, value_rule in value_list.rules :
                key_rule => merge(
                  value_rule,
                  {
                    rule_name = key_rule 

                    # se recrean los objetosd e las acciones para añadir a cada una su index correspondiente
                    actions = [
                      for i in range(length(value_rule.actions)) :
                      merge(
                        value_rule.actions[i],
                        {
                          action_index = i
                        }
                      )
                    ]
                  }
                )
              }

              # al tratarse de un map de objetos, para obtener únicamente el objeto que representa la regla, sin incluir su nombre como clave que apunta al mismo, debemos obtener el nombre de la regla por defecto
              default_rule = merge(
                value_list.rules[
                  # obtener el nombre de la regla por defecto
                  [
                    for key_rule, value_rule in value_list.rules :
                    key_rule
                    if (
                      value_rule.is_default
                    )
                  ][0]
                ],
                {
                  # el nombre completo de la regla es la concatenacion del nombre del LB, del listener y de la regla 
                  rule_complete_name = (
                    join(
                      "_",
                      [
                        key,
                        key_list,
                        # obtenemos el nombre de la regla por defecto
                        [
                          for key_rule, value_rule in value_list.rules :
                          key_rule
                          if (
                            value_rule.is_default 
                          )
                        ][0]
                      ]
                    )                
                  )

                  # este array contiene la misma informacion que los valores de entrada para la acciones declaradas en la regla por defecto, solo que añadiendo algunas propiedades adicionales que seran necesarias posteriormente, como el index de la accion
                  actions = [
                    for i in range(length([
                      for key_rule, value_rule in value_list.rules :
                      value_rule
                      if (
                        value_rule.is_default 
                      )
                    ][0].actions)) :
                    merge(
                      [
                        for key_rule, value_rule in value_list.rules :
                        value_rule
                        if (
                          value_rule.is_default 
                        )
                      ][0].actions[i],
                      {
                        action_index = i
                      }
                    )
                  ]
                }
              )
            }
          )
        }
      }
    :
      null
  )

  # map donde se organizan todos los listeners declarados en una jerarquia plana, sin depender de los LBs a los que pertenecen, y se crean propiedades para indicar el LB del que proviene cada listener y si se trata de un NLB o no
  # las claves son una concatenacion entre el nombre del LB al que pertenecen y el del listener
  __load_balancer_listeners_map = merge([
    for key, value in local.__load_balancer_listeners_per_lb_map :
    {
      for key_list, value_list in value :
      value_list.listener_complete_name => value_list
    }
  ]...)

  ##################################################
  # LOAD BALANCER - LISTENERS - NLB
  ##################################################

  # un map donde se organizan todos los NLBs en un map, y dentro tienen un map con los nombres de sus listeners y sus objetos representativos
  __load_balancer_listeners_per_nlb_map = {
    for key, value in local.__network_load_balancers_map :
    key => local.__load_balancer_listeners_per_lb_map[key]
  } 

  # map donde se organizan todos los listeners de NLBs declarados en una jerarquia plana, sin depender de los LBs a los que pertenecen
  # las claves son una concatenacion entre el nombre del LB al que pertenecen y el del listener
  __load_balancer_nlb_listeners_map = merge([
    for key, value in local.__load_balancer_listeners_per_nlb_map :
    {
      for key_list, value_list in value :
      value_list.listener_complete_name => value_list
    }
  ]...)

  ##################################################
  # LOAD BALANCER - LISTENERS - ALB
  ##################################################

  # un map donde se organizan todos los ALBs en un map, y dentro tienen un map con los nombres de sus listeners y sus objetos representativos
  __load_balancer_listeners_per_alb_map = {
    for key, value in local.__application_load_balancers_map :
    key => local.__load_balancer_listeners_per_lb_map[key]
  } 

  # map donde se organizan todos los listeners de NLBs declarados en una jerarquia plana, sin depender de los LBs a los que pertenecen
  # las claves son una concatenacion entre el nombre del LB al que pertenecen y el del listener
  __load_balancer_alb_listeners_map = merge([
    for key, value in local.__load_balancer_listeners_per_alb_map :
    {
      for key_list, value_list in value :
      value_list.listener_complete_name => value_list
    }
  ]...)

  ##################################################
  # LOAD BALANCER - LISTENERS - RULES
  ##################################################

  # un map donde se organizan todos los listeners en un map, y dentro tienen un map con los nombres de sus reglas y sus objetos representativos, sin distinguir entra las reglas por defecto y las demas
  __load_balancer_listeners_rules_per_listener_map = {
    for key, value in local.__load_balancer_listeners_map :
    key => {
      for key_rule, value_rule in value.rules :
      key_rule => merge(
        value_rule,
        {
          lb_name = value.lb_name 
          is_nlb = value.is_nlb
          listener_name = value.listener_name
          listener_complete_name = value.listener_complete_name
          rule_name = key_rule
          # nombre completo de la regla, que concatena el nombre completo del listener al que pertenece, y el de la propia regla
          rule_complete_name = join(
            "_",
            [
              value.listener_complete_name,
              key_rule
            ]
          )
        }
      )
    }
  }

  # map donde se organizan todas las reglas declaradas en una jerarquia plana, sin depender de los listeners a los que pertenecen, y sin distinguir entra las reglas por defecto y las demas
  # las claves son una concatenacion entre el nombre del listener al que pertenecen y el de la regla
  __load_balancer_listener_rules_map = merge([
    for key, value in local.__load_balancer_listeners_rules_per_listener_map :
    {
      for key_rule, value_rule in value :
      value_rule.rule_complete_name => value_rule
    }
  ]...)

  ##################################################
  # LOAD BALANCER - LISTENERS - RULES - NLB
  ##################################################

  # un map donde se organizan los listeners que pertenecen a NLBs en un map, y dentro tienen un map con los nombres de sus reglas y sus objetos representativos, sin distinguir entra las reglas por defecto y las demas
  __load_balancer_listeners_rules_nlb_per_listener_map = {
    for key, value in local.__load_balancer_nlb_listeners_map :
    key => {
      for key_rule, value_rule in value.rules :
      key_rule => merge(
        value_rule,
        {
          lb_name = value.lb_name 
          is_nlb = value.is_nlb
          listener_name = value.listener_name
          listener_complete_name = value.listener_complete_name
          rule_name = key_rule
          # nombre completo de la regla, que concatena el nombre completo del listener al que pertenece, y el de la propia regla
          rule_complete_name = join(
            "_",
            [
              value.listener_complete_name,
              key_rule
            ]
          )
        }
      )
    }
  }

  # map donde se organizan las reglas que pertenecen a listeners de NLBs, declaradas en una jerarquia plana, sin depender de los listeners a los que pertenecen, y sin distinguir entra las reglas por defecto y las demas
  # las claves son una concatenacion entre el nombre del listener al que pertenecen y el de la regla
  __load_balancer_listener_rules_nlb_map = merge([
    for key, value in local.__load_balancer_listeners_rules_nlb_per_listener_map :
    {
      for key_rule, value_rule in value :
      value_rule.rule_complete_name => value_rule
    }
  ]...)

  ##################################################
  # LOAD BALANCER - LISTENERS - RULES - ALB
  ##################################################

  # un map donde se organizan los listeners que pertenecen a ALBs en un map, y dentro tienen un map con los nombres de sus reglas y sus objetos representativos, sin distinguir entra las reglas por defecto y las demas
  __load_balancer_listeners_rules_alb_per_listener_map = {
    for key, value in local.__load_balancer_alb_listeners_map :
    key => {
      for key_rule, value_rule in value.rules :
      key_rule => merge(
        value_rule,
        {
          lb_name = value.lb_name 
          is_nlb = value.is_nlb
          listener_name = value.listener_name
          listener_complete_name = value.listener_complete_name
          rule_name = key_rule
          # nombre completo de la regla, que concatena el nombre completo del listener al que pertenece, y el de la propia regla
          rule_complete_name = join(
            "_",
            [
              value.listener_complete_name,
              key_rule
            ]
          )
        }
      )
    }
  }

  # map donde se organizan las reglas que pertenecen a listeners de ALBs, declaradas en una jerarquia plana, sin depender de los listeners a los que pertenecen, y sin distinguir entra las reglas por defecto y las demas
  # las claves son una concatenacion entre el nombre del listener al que pertenecen y el de la regla
  __load_balancer_listener_rules_alb_map = merge([
    for key, value in local.__load_balancer_listeners_rules_alb_per_listener_map :
    {
      for key_rule, value_rule in value :
      value_rule.rule_complete_name => value_rule
    }
  ]...)

  ##################################################
  # LOAD BALANCER - LISTENERS - RULES - ACTIONS - FORWARD
  ##################################################

  # un map donde se organizan todos los listeners en un map, y dentro tienen un map con los nombres de sus reglas, y dentro un array solamente con las acciones de tipo forward y sus objetos representativos, sin distinguir entra las reglas por defecto y las demas
  __load_balancer_listeners_forward_actions_per_rule_per_listener_map = {
    for key, value in local.__load_balancer_listeners_rules_per_listener_map :
    key => {
      for key_rule, value_rule in value :
      key_rule => [
        for i in value_rule.actions :
        merge(
          i,
          {
            lb_name = value_rule.lb_name 
            is_nlb = value_rule.is_nlb
            listener_name = value_rule.listener_name
            listener_complete_name = value_rule.listener_complete_name
            rule_name = value_rule.rule_name
            # nombre completo de la regla, que concatena el nombre completo del listener al que pertenece, y el de la propia regla
            rule_complete_name = value_rule.rule_complete_name
            action_complete_name = join(
              "_",
              [
                value_rule.rule_complete_name,
                i.action_index
              ]
            )
          }
        )
        if (
          i.forward != null
        )
      ]
    }
    if (
      contains(
        [
          for key_rule, value_rule in value :
          true 
          if (
            length(
              [
                for i in value_rule.actions :
                i 
                if (
                  i.forward != null
                )
              ]
            ) > 0
          )
        ],
        true 
      )
    )
  }

  # un map donde las claves son los nombres completos de los listeners (concatenacion del nombre del LB y el del listener), y apuntan a maps donde aparecen todas las acciones de tipo forward de sus reglas, organizadas por nombre completo (concatenacion de nombre de LB, listener, regla, e index de la accion). 
  __load_balancer_listeners_forward_actions_per_listener_map = {
    for key, value in local.__load_balancer_listeners_forward_actions_per_rule_per_listener_map :
    key => merge([
      for key_rule, value_rule in value :
      {
        for i in range(length(value_rule)) :
        value_rule[i].action_complete_name => value_rule[i]
      }
    ]...)
  }

  # map donde se organizan todas las acciones de tipo forward declaradas en una jerarquia plana, sin depender de los listeners o reglas a las que pertenecen, y sin distinguir entra las accionespor defecto y las demas
  # las claves son una concatenacion entre el nombre completo del listener, el nombre de la regla, y el index de la accion
  __load_balancer_listeners_forward_actions_map = merge([
    for key, value in local.__load_balancer_listeners_forward_actions_per_listener_map :
    value
  ]...)

  ##################################################
  # LOAD BALANCER - LISTENERS - RULES - ACTIONS - FORWARD - NLB
  ##################################################

  # un map donde se organizan solamente los listeners que pertenecen a NLBs en un map, y dentro tienen un map con los nombres de sus reglas, y dentro un array solamente con las acciones de tipo forward y sus objetos representativos, sin distinguir entra las reglas por defecto y las demas
  __load_balancer_listeners_forward_actions_per_rule_per_listener_nlb_map = {
    for key, value in local.__load_balancer_listeners_rules_nlb_per_listener_map :
    key => {
      for key_rule, value_rule in value :
      key_rule => [
        for i in range(length(value_rule.actions)) :
        merge(
          value_rule.actions[i],
          # al final de esta linea, no se usa [i] sino [0] porque como solamente puede haber una accion de cada tipo por regla, sabemos que la accion tipo forward de esta regla, en la estructura de datos seleccionada, está siempre en la posicion 0
          local.__load_balancer_listeners_forward_actions_per_rule_per_listener_map[value_rule.listener_complete_name][value_rule.rule_name][0]          
        )
        if (
          value_rule.actions[i].forward != null
        )
      ]
    }
    if (
      contains(
        [
          for key_rule, value_rule in value :
          true 
          if (
            length(
              [
                for i in value_rule.actions :
                i 
                if (
                  i.forward != null
                )
              ]
            ) > 0
          )
        ],
        true 
      )
    )
  }

  # un map donde las claves son los nombres completos de los listeners que pertenecen a NLBs (concatenacion del nombre del LB y el del listener), y apuntan a maps donde aparecen todas las acciones de tipo forward de sus reglas, organizadas por nombre completo (concatenacion de nombre de LB, listener, regla, e index de la accion). 
  __load_balancer_listeners_forward_actions_per_listener_nlb_map = {
    for key, value in local.__load_balancer_listeners_forward_actions_per_rule_per_listener_nlb_map :
    key => merge([
      for key_rule, value_rule in value :
      {
        for i in range(length(value_rule)) :
        value_rule[i].action_complete_name => value_rule[i]
      }
    ]...)
  }

  # map donde se organizan todas las acciones de tipo forward pertenecientes a NLBs declaradas en una jerarquia plana, sin depender de los listeners o reglas a las que pertenecen, y sin distinguir entra las accionespor defecto y las demas
  # las claves son una concatenacion entre el nombre completo del listener, el nombre de la regla, y el index de la accion
  __load_balancer_listeners_forward_actions_nlb_map = merge([
    for key, value in local.__load_balancer_listeners_forward_actions_per_listener_nlb_map :
    value
  ]...)

  ##################################################
  # LOAD BALANCER - LISTENERS - RULES - FORWARD - ALB
  ##################################################

  # un map donde se organizan solamente los listeners que pertenecen a ALBs en un map, y dentro tienen un map con los nombres de sus reglas, y dentro un array solamente con las acciones de tipo forward y sus objetos representativos, sin distinguir entra las reglas por defecto y las demas
  __load_balancer_listeners_forward_actions_per_rule_per_listener_alb_map = {
    for key, value in local.__load_balancer_listeners_rules_alb_per_listener_map :
    key => {
      for key_rule, value_rule in value :
      key_rule => [
        for i in range(length(value_rule.actions)) :
        merge(
          value_rule.actions[i],
          # al final de esta linea, no se usa [i] sino [0] porque como solamente puede haber una accion de cada tipo por regla, sabemos que la accion tipo forward de esta regla, en la estructura de datos seleccionada, está siempre en la posicion 0
          local.__load_balancer_listeners_forward_actions_per_rule_per_listener_map[value_rule.listener_complete_name][value_rule.rule_name][0]
        )
        if (
          value_rule.actions[i].forward != null
        )
      ]
    }
    if (
      contains(
        [
          for key_rule, value_rule in value :
          true 
          if (
            length(
              [
                for i in value_rule.actions :
                i 
                if (
                  i.forward != null
                )
              ]
            ) > 0
          )
        ],
        true 
      )
    )
  }

  # un map donde las claves son los nombres completos de los listeners que pertenecen a ALBs (concatenacion del nombre del LB y el del listener), y apuntan a maps donde aparecen todas las acciones de tipo forward de sus reglas, organizadas por nombre completo (concatenacion de nombre de LB, listener, regla, e index de la accion). 
  __load_balancer_listeners_forward_actions_per_listener_alb_map = {
    for key, value in local.__load_balancer_listeners_forward_actions_per_rule_per_listener_alb_map :
    key => merge([
      for key_rule, value_rule in value :
      {
        for i in range(length(value_rule)) :
        value_rule[i].action_complete_name => value_rule[i]
      }
    ]...)
  }

  # map donde se organizan todas las acciones de tipo forward pertenecientes a ALBs declaradas en una jerarquia plana, sin depender de los listeners o reglas a las que pertenecen, y sin distinguir entra las accionespor defecto y las demas
  # las claves son una concatenacion entre el nombre completo del listener, el nombre de la regla, y el index de la accion
  __load_balancer_listeners_forward_actions_alb_map = merge([
    for key, value in local.__load_balancer_listeners_forward_actions_per_listener_alb_map :
    value
  ]...)

  ##################################################
  # LOAD BALANCER - LISTENERS - RULES - FIXED RESPONSE
  ##################################################

  # un map donde se organizan solamente los listeners en un map, y dentro tienen un map con los nombres de sus reglas, y dentro un array solamente con las acciones de tipo fixed_response y sus objetos representativos, sin distinguir entra las reglas por defecto y las demas
  __load_balancer_listeners_fixed_response_actions_per_rule_per_listener_map = {
    # sabemos que las acciones de tipo fixed response son exclusivas de ALBs, por lo que el bucle solamente cubre a los ALBs
    for key, value in local.__load_balancer_listeners_rules_alb_per_listener_map :
    key => {
      for key_rule, value_rule in value :
      key_rule => [
        for i in range(length(value_rule.actions)) :
        merge(
          value_rule.actions[i],
          {
            lb_name = value_rule.lb_name 
            is_nlb = value_rule.is_nlb
            listener_name = value_rule.listener_name
            listener_complete_name = value_rule.listener_complete_name
            rule_name = value_rule.rule_name
            # nombre completo de la regla, que concatena el nombre completo del listener al que pertenece, y el de la propia regla
            rule_complete_name = value_rule.rule_complete_name
            action_complete_name = join(
              "_",
              [
                value_rule.rule_complete_name,
                tostring(i)
              ]
            )
            action_index = i
          }
        )
        if (
          value_rule.actions[i].fixed_response != null
        )
      ]
    }
    if (
      contains(
        [
          for key_rule, value_rule in value :
          true 
          if (
            length(
              [
                for i in value_rule.actions :
                i 
                if (
                  i.fixed_response != null
                )
              ]
            ) > 0
          )
        ],
        true 
      )
    )
  }

  # un map donde las claves son los nombres completos de los listeners (concatenacion del nombre del LB y el del listener), y apuntan a maps donde aparecen todas las acciones de tipo fixed_response de sus reglas, organizadas por nombre completo (concatenacion de nombre de LB, listener, regla, e index de la accion). 
  __load_balancer_listeners_fixed_response_actions_per_listener_map = {
    for key, value in local.__load_balancer_listeners_fixed_response_actions_per_rule_per_listener_map :
    key => merge([
      for key_rule, value_rule in value :
      {
        for i in range(length(value_rule)) :
        value_rule[i].action_complete_name => value_rule[i]
      }
    ]...)
  }

  # map donde se organizan todas las acciones de tipo fixed_response declaradas en una jerarquia plana, sin depender de los listeners o reglas a las que pertenecen, y sin distinguir entra las accionespor defecto y las demas
  # las claves son una concatenacion entre el nombre completo del listener, el nombre de la regla, y el index de la accion
  __load_balancer_listeners_fixed_response_actions_map = merge([
    for key, value in local.__load_balancer_listeners_fixed_response_actions_per_listener_map :
    value
  ]...)

  # este map es similar a __load_balancer_listeners_fixed_response_actions_map, pero se modifica la propiedad fixed_response para que el acceso a su información sea más sencillo, ya que para el momento en que este map se crea, ya se han validado todos los métodos en que se puede nutrir al objeto con contenido web
  load_balancer_listener_fixed_response_actions_map_pre = (
    # este condicional nos asegura que todos los pre checks de validacion de metodos de entrada de reglas tipo fixed response se han completado, ya que si este valor local se computa antes de eso, puede dar lugar a rutas de archivos incoherentes
    null_resource.pre_check_load_balancer_listener_rules_fixed_response_message_body_web_content_status_codes_accepted_value != null ?
      {
        for key, value in local.__load_balancer_listeners_fixed_response_actions_map :
        key => merge(
          value,
          {
            fixed_response = {
              content_type = value.fixed_response.content_type

              status_code = value.fixed_response.status_code

              # se recrea el objeto y los metodos en que se puede obtener contenido
              message_body = {
                # en lugar de que local_file sea un objeto, como en var, ahora apunta a una string simplemente, ya no es necesario saber de donde proviene el archivo 
                local_file = (
                  value.fixed_response.message_body.local_file != null ?
                    value.fixed_response.message_body.local_file.relative_path != null ?
                      value.fixed_response.message_body.local_file.relative_path
                    :
                      value.fixed_response.message_body.local_file.relative_module_path != null ?
                        # en el caso de relative_module_path, se apendiza la ruta indicada por el usuario a la ruta del submodulo
                        join(
                          "/",
                          [
                            path.module,
                            value.fixed_response.message_body.local_file.relative_module_path
                          ]
                        )
                      :
                        value.fixed_response.message_body.local_file.absolute_path != null ?
                          value.fixed_response.message_body.local_file.absolute_path
                        : 
                          null
                  : 
                    null
                )

                content = (
                  value.fixed_response.message_body.content != null ?
                    value.fixed_response.message_body.content
                  : 
                    null
                )

                web_content = (
                  value.fixed_response.message_body.web_content != null ?
                    value.fixed_response.message_body.web_content
                  : 
                    null
                )
              }
            }
          }
        )
      }
    : 
      null
  )

  ##################################################
  # LOAD BALANCER - LISTENERS - RULES - REDIRECT
  ##################################################

  # un map donde se organizan solamente los listeners en un map, y dentro tienen un map con los nombres de sus reglas, y dentro un array solamente con las acciones de tipo redirect y sus objetos representativos, sin distinguir entra las reglas por defecto y las demas
  __load_balancer_listeners_redirect_actions_per_rule_per_listener_map = {
    # sabemos que las acciones de tipo fixed response son exclusivas de ALBs, por lo que el bucle solamente cubre a los ALBs
    for key, value in local.__load_balancer_listeners_rules_alb_per_listener_map :
    key => {
      for key_rule, value_rule in value :
      key_rule => [
        for i in range(length(value_rule.actions)) :
        merge(
          value_rule.actions[i],
          {
            lb_name = value_rule.lb_name 
            is_nlb = value_rule.is_nlb
            listener_name = value_rule.listener_name
            listener_complete_name = value_rule.listener_complete_name
            rule_name = value_rule.rule_name
            # nombre completo de la regla, que concatena el nombre completo del listener al que pertenece, y el de la propia regla
            rule_complete_name = value_rule.rule_complete_name
            action_complete_name = join(
              "_",
              [
                value_rule.rule_complete_name,
                tostring(i)
              ]
            )
            action_index = i
          }
        )
        if (
          value_rule.actions[i].redirect != null
        )
      ]
    }
    if (
      contains(
        [
          for key_rule, value_rule in value :
          true 
          if (
            length(
              [
                for i in value_rule.actions :
                i 
                if (
                  i.redirect != null
                )
              ]
            ) > 0
          )
        ],
        true 
      )
    )
  }

  # un map donde las claves son los nombres completos de los listeners (concatenacion del nombre del LB y el del listener), y apuntan a maps donde aparecen todas las acciones de tipo redirect de sus reglas, organizadas por nombre completo (concatenacion de nombre de LB, listener, regla, e index de la accion). 
  __load_balancer_listeners_redirect_actions_per_listener_map = {
    for key, value in local.__load_balancer_listeners_redirect_actions_per_rule_per_listener_map :
    key => merge([
      for key_rule, value_rule in value :
      {
        for i in range(length(value_rule)) :
        value_rule[i].action_complete_name => value_rule[i]
      }
    ]...)
  }

  # map donde se organizan todas las acciones de tipo redirect declaradas en una jerarquia plana, sin depender de los listeners o reglas a las que pertenecen, y sin distinguir entra las accionespor defecto y las demas
  # las claves son una concatenacion entre el nombre completo del listener, el nombre de la regla, y el index de la accion
  __load_balancer_listeners_redirect_actions_map = merge([
    for key, value in local.__load_balancer_listeners_redirect_actions_per_listener_map :
    value
  ]...)

  ##################################################
  # LOAD BALANCER - LISTENERS - RULES - AUTHENTICATE OIDC
  ##################################################

  # un map donde se organizan solamente los listeners en un map, y dentro tienen un map con los nombres de sus reglas, y dentro un array solamente con las acciones de tipo authenticate_oidc y sus objetos representativos, sin distinguir entra las reglas por defecto y las demas
  __load_balancer_listeners_authenticate_oidc_actions_per_rule_per_listener_map = {
    # sabemos que las acciones de tipo authenticate_oidc son exclusivas de ALBs, por lo que el bucle solamente cubre a los ALBs
    for key, value in local.__load_balancer_listeners_rules_alb_per_listener_map :
    key => {
      for key_rule, value_rule in value :
      key_rule => [
        for i in range(length(value_rule.actions)) :
        merge(
          value_rule.actions[i],
          {
            lb_name = value_rule.lb_name 
            is_nlb = value_rule.is_nlb
            listener_name = value_rule.listener_name
            listener_complete_name = value_rule.listener_complete_name
            rule_name = value_rule.rule_name
            # nombre completo de la regla, que concatena el nombre completo del listener al que pertenece, y el de la propia regla
            rule_complete_name = value_rule.rule_complete_name
            action_complete_name = join(
              "_",
              [
                value_rule.rule_complete_name,
                tostring(i)
              ]
            )
            action_index = i
          }
        )
        if (
          value_rule.actions[i].authenticate_oidc != null
        )
      ]
    }
    if (
      contains(
        [
          for key_rule, value_rule in value :
          true 
          if (
            length(
              [
                for i in value_rule.actions :
                i 
                if (
                  i.authenticate_oidc != null
                )
              ]
            ) > 0
          )
        ],
        true 
      )
    )
  }

  # un map donde las claves son los nombres completos de los listeners (concatenacion del nombre del LB y el del listener), y apuntan a maps donde aparecen todas las acciones de tipo authenticate_oidc de sus reglas, organizadas por nombre completo (concatenacion de nombre de LB, listener, regla, e index de la accion). 
  __load_balancer_listeners_authenticate_oidc_actions_per_listener_map = {
    for key, value in local.__load_balancer_listeners_authenticate_oidc_actions_per_rule_per_listener_map :
    key => merge([
      for key_rule, value_rule in value :
      {
        for i in range(length(value_rule)) :
        value_rule[i].action_complete_name => value_rule[i]
      }
    ]...)
  }

  # map donde se organizan todas las acciones de tipo authenticate_oidc declaradas en una jerarquia plana, sin depender de los listeners o reglas a las que pertenecen, y sin distinguir entra las accionespor defecto y las demas
  # las claves son una concatenacion entre el nombre completo del listener, el nombre de la regla, y el index de la accion
  __load_balancer_listeners_authenticate_oidc_actions_map = merge([
    for key, value in local.__load_balancer_listeners_authenticate_oidc_actions_per_listener_map :
    value
  ]...)

  ##################################################
  # LOAD BALANCER - LISTENERS - RULES - JWT VALIDATION
  ##################################################

  # un map donde se organizan solamente los listeners en un map, y dentro tienen un map con los nombres de sus reglas, y dentro un array solamente con las acciones de tipo jwt_validation y sus objetos representativos, sin distinguir entra las reglas por defecto y las demas
  __load_balancer_listeners_jwt_validation_actions_per_rule_per_listener_map = {
    # sabemos que las acciones de tipo jwt_validation son exclusivas de ALBs, por lo que el bucle solamente cubre a los ALBs
    for key, value in local.__load_balancer_listeners_rules_alb_per_listener_map :
    key => {
      for key_rule, value_rule in value :
      key_rule => [
        for i in range(length(value_rule.actions)) :
        merge(
          value_rule.actions[i],
          {
            lb_name = value_rule.lb_name 
            is_nlb = value_rule.is_nlb
            listener_name = value_rule.listener_name
            listener_complete_name = value_rule.listener_complete_name
            rule_name = value_rule.rule_name
            # nombre completo de la regla, que concatena el nombre completo del listener al que pertenece, y el de la propia regla
            rule_complete_name = value_rule.rule_complete_name
            action_complete_name = join(
              "_",
              [
                value_rule.rule_complete_name,
                tostring(i)
              ]
            )
            action_index = i
          }
        )
        if (
          value_rule.actions[i].jwt_validation != null
        )
      ]
    }
    if (
      contains(
        [
          for key_rule, value_rule in value :
          true 
          if (
            length(
              [
                for i in value_rule.actions :
                i 
                if (
                  i.jwt_validation != null
                )
              ]
            ) > 0
          )
        ],
        true 
      )
    )
  }

  # un map donde las claves son los nombres completos de los listeners (concatenacion del nombre del LB y el del listener), y apuntan a maps donde aparecen todas las acciones de tipo jwt_validation de sus reglas, organizadas por nombre completo (concatenacion de nombre de LB, listener, regla, e index de la accion). 
  __load_balancer_listeners_jwt_validation_actions_per_listener_map = {
    for key, value in local.__load_balancer_listeners_jwt_validation_actions_per_rule_per_listener_map :
    key => merge([
      for key_rule, value_rule in value :
      {
        for i in range(length(value_rule)) :
        value_rule[i].action_complete_name => value_rule[i]
      }
    ]...)
  }

  # map donde se organizan todas las acciones de tipo authenticate_oidc declaradas en una jerarquia plana, sin depender de los listeners o reglas a las que pertenecen, y sin distinguir entra las accionespor defecto y las demas
  # las claves son una concatenacion entre el nombre completo del listener, el nombre de la regla, y el index de la accion
  __load_balancer_listeners_jwt_validation_actions_map = merge([
    for key, value in local.__load_balancer_listeners_jwt_validation_actions_per_listener_map :
    value
  ]...)
}