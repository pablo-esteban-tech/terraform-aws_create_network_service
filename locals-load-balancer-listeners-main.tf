locals {
  ##################################################
  # LOAD BALANCER - LISTENERS - MAIN - ALB
  ##################################################
 
  # map donde aparecen los listeners para ALBs, con los objetos pulidos para ser procesados por el recurso aws_lb_listener, y ademas se contempla el validate_only
  application_load_balancer_listeners_map = {
    for key, value in local.__load_balancer_alb_listeners_map :
    key => merge(
      value,
      {
        tls_options = (
          contains(
            local.load_balancer_listener_tls_options_protocol_required_values,
            value.protocol
          ) ? 
            merge(
              value.tls_options,
              {
                # TODO cuando se implemente la posibilidad de crear un certificado en este modulo, sera necesario remodelar esta opcion
                certificate = value.tls_options.certificate.existing.arn
              }
            )
          :
            {
              certificate = null
              ssl_policy = null
              alpn_policy = null
            }
        )

        routing_http_response = (
          # como es posible que la propiedad valga null, lo consultamos, y en tal caso la recreamos con los valores por defecto definidos por este modulo
          value.routing_http_response != null ?
            merge(
              value.routing_http_response,
              {
                access_control = merge(
                  value.routing_http_response.access_control,
                  {
                    # si esta propiedad en los valores de entrada es false, el valor a pasarle al recurso es null, si es true, el valor a pasar es true
                    allow_credentials = (
                      value.routing_http_response.access_control.allow_credentials ?
                        true
                      :
                        null
                    )
                  }
                )
              }
            )
          :
            {
              server_enabled = true
              strict_transport_security_header_value = "max-age=31536000; includeSubDomains; preload"
              content_security_policy_header_value = null

              access_control = {
                allow_origin = null
                allow_methods = null
                allow_headers = null
                allow_credentials = null
                expose_headers = null
                max_age = null
              }
            }
        )

        default_rule = merge(
          value.default_rule,
          {
            actions = [
              for i in value.default_rule.actions :
              merge(
                i,
                {
                  # dependiendo de la clase de accion que se haya declarado, el tipo será de una manera u otra
                  type = (
                    [ 
                      # para averiguar el tipo de regla que se ha decidido declarar, se recurre a un list donde aparecen los posibles tipos de regla a declarar en este tipo de LB, y se consulta si el bloque propio de cada tipo de regla tiene algun valor en esta acción (solo uno lo puede tener) 
                      for j in local.load_balancer_listener_rules_alb_allowed_actions :
                      j                
                      if (
                        i[
                          replace(j, "-", "_")
                        ] != null
                      )
                    ][0]
                  )

                  order = (i.action_index + 1)
                },
                {
                  # se crea una propiedad con el nombre de cada tipo de accion, que o bien apunta a un array vacio en caso de que no se le haya dado valor, o encapsula el valor en un array si se le ha dado valor
                  for j in local.load_balancer_listener_rules_alb_allowed_actions :
                  "${replace(j, "-", "_")}" => (
                    i[replace(j, "-", "_")] != null ?
                      [
                        i[replace(j, "-", "_")]
                      ]
                    :
                      []
                  )
                },
                {
                  # se sobrescribe el valor de las acciones de tipo fixed_response, que requieren más procesamiento 
                  fixed_response = (
                    i.fixed_response != null ?
                      [
                        merge(
                          i.fixed_response,
                          {
                            # obtener el cuerpo del mensaje, para ello primero se consulta si en local.load_balancer_listener_fixed_response_rules_map_pre se ha indicado una ruta de archivo, para de esa manera obtener la ruta al archivo directamente, sin repetir comprobaciones
                            # ademas se trunca el contenido a un maximo de 1024 caracteres
                            message_body = substr(
                              (
                                (
                                  local.load_balancer_listener_fixed_response_actions_map_pre[
                                    # para identificar esta accion en el map hay que computar su nombre completo, que es la concatenacoin del nombre completo de la regla, y el index de la accion
                                    join(
                                      "_",
                                      [
                                        value.default_rule.rule_complete_name,
                                        i.action_index
                                      ]
                                    )
                                  ].fixed_response.message_body.local_file != null
                                ) ?
                                    # si se indica el contenido web a traves de un archivo, se obtiene de la ruta indicada 
                                    file (
                                      local.load_balancer_listener_fixed_response_actions_map_pre[
                                        # para identificar esta accion en el map hay que computar su nombre completo, que es la concatenacoin del nombre completo de la regla, y el index de la accion
                                        join(
                                          "_",
                                          [
                                            value.default_rule.rule_complete_name,
                                            i.action_index
                                          ]
                                        )
                                      ].fixed_response.message_body.local_file
                                    )
                                  :
                                    (
                                      # si se ha indicado el contenido directamente, no se realizan mas calculos
                                      i.fixed_response.message_body.content != null ?
                                        i.fixed_response.message_body.content
                                      :
                                        # como ultima opcion se obtiene el contenido de un sitio web, a traves del data source http
                                        data.http.load_balancer_listener_fixed_response_rules_message_body_web_content[
                                          # para identificar esta accion en el map hay que computar su nombre completo, que es la concatenacoin del nombre completo de la regla, y el index de la accion
                                          join(
                                            "_",
                                            [
                                              value.default_rule.rule_complete_name,
                                              i.action_index
                                            ]
                                          )
                                        ].response_body
                                    )
                              ),
                              0,
                              1023
                            )
                          }
                        )
                      ]
                    :
                      []
                  )

                  # se sobrescribe el valor de las acciones de tipo jwt_validation, que requieren más procesamiento 
                  jwt_validation = (
                    i.jwt_validation != null ?
                      [
                        merge(
                          i.jwt_validation,
                          {
                            claims = [
                              for j in i.jwt_validation.claims :
                              merge(
                                j,
                                {
                                  # esta propiedad valdrá single-string si values es un array con una sola posicion, ó string-array si tiene más de una
                                  format = (
                                    length(j.values) > 1 ?
                                      "string-array"
                                    :
                                      "single-string"
                                  )
                                }
                              )
                            ]
                          }
                        )
                      ]
                    :
                      []
                  )
                }
              )
            ]
          }
        )

        tags = merge(
          value.tags,
          {
            load_balancer_name = value.lb_name
            load_balancer_type = "application"
            listener_name = value.listener_name
            listener_complete_name = value.listener_complete_name

            port = value.port
            protocol = value.protocol
          }
        )
      }
    )
    if (
      ! var.validate_only
    )
  }

  ##################################################
  # LOAD BALANCER - LISTENERS - MAIN - RULES - ALB
  ##################################################

  # map donde aparecen las reglas adicionales de listeners para ALBs, con los objetos pulidos para ser procesados por el provider AWS, y ademas se contempla el validate_only
  application_load_balancer_listener_additional_rules = {
    for key, value in local.__load_balancer_listener_rules_alb_map :
    key => merge(
      value,
      {
        # las condiciones, si bien en los valores de entrada son un map con cada tipo de condicion en el mismo objeto, se convierten aquí en un list de objetos, y en cada posicion se incluye un objeto donde todas las clases de condición valen [] (un array vacio para no activar su bloque dinamico correspondiente) salvo una de ellas, que adquiere su valor de los valores de entrada (solo si tiene valor)
        conditions = [
          # el array tendrá tantas posiciones como tipos de condiciones tenga este tipo de LB, con valor
          for i in local.load_balancer_listener_rule_condition_alb_allowed_types :
          merge(
            {
              # se crea cada objeto inicial, donde cada tipo de condicion apunta a [], es decir no se comprueba cuáles tienen valor y cuales no
              for j in local.load_balancer_listener_rule_condition_alb_allowed_types :
              "${j}" => []
            },
            {
              # se sobrescribe el valor del tipo de condición dado anteriormente que sea el de la vuelta actual del bucle, para encapsular su valor efectivo en un array
              "${i}" = [value.conditions[i]]
            },
            {
              # en el caso de algunos tipos de condicion como query_string, en los valores de entrada ya son arrays, y por tanto no es necesario encapsularlos en otro más (de hecho hace que no funcione)
              # por tanto la solucion más sencilla es sobrescribir el valor dado anteriormente a estos tipos de condiciones, para no encapsularlos en un array, pero solo si se trata del tipo de condicion de la vuelta actual del bucle
              for j in local.load_balancer_listener_rule_condition_alb_array_types :
              "${j}" => coalesce(
                value.conditions[j],
                []
              )
              if (
                i == j
              )
            }
          )
          if (
            value.conditions[i] != null
          )
        ]

        actions = [
          for i in value.actions :
          merge(
            i,
            {
              type = (
                [ 
                  # para averiguar el tipo de regla que se ha decidido declarar, se recurre a un list donde aparecen los posibles tipos de regla a declarar en este tipo de LB, y se consulta si el bloque propio de cada tipo de regla tiene algun valor en esta acción (solo uno lo puede tener) 
                  for j in local.load_balancer_listener_rules_alb_allowed_actions :
                  j                
                  if (
                    i[
                      replace(j, "-", "_")
                    ] != null
                  )
                ][0]
              )

              order = (i.action_index + 1)
            },
            {
              # se crea una propiedad con el nombre de cada tipo de accion, que o bien apunta a un array vacio en caso de que no se le haya dado valor, o ecapsula el valor en un array si se le ha dado valor
              for j in local.load_balancer_listener_rules_alb_allowed_actions :
              "${replace(j, "-", "_")}" => (
                i[replace(j, "-", "_")] != null ?
                  [
                    i[replace(j, "-", "_")]
                  ]
                :
                  []
              )
            },
            {
              # se sobrescribe el valor de las acciones de tipo fixed_response, que requieren más procesamiento 
              fixed_response = (
                i.fixed_response != null ?
                  [
                    merge(
                      i.fixed_response,
                      {
                        # obtener el cuerpo del mensaje, para ello primero se consulta si en local.load_balancer_listener_fixed_response_rules_map_pre se ha indicado una ruta de archivo, para de esa manera obtener la ruta al archivo directamente, sin repetir comprobaciones
                        # ademas se trunca el contenido para que no supere 1024 caracteres
                        message_body = substr(
                          (
                            (
                              local.load_balancer_listener_fixed_response_actions_map_pre[
                                # para identificar esta accion en el map hay que computar su nombre completo, que es la concatenacoin del nombre completo de la regla, y el index de la accion
                                join(
                                  "_",
                                  [
                                    value.rule_complete_name,
                                    i.action_index
                                  ]
                                )
                              ].fixed_response.message_body.local_file != null
                            ) ?
                                # si se indica el contenido web a traves de un archivo, se obtiene de la ruta indicada 
                                file (
                                  local.load_balancer_listener_fixed_response_actions_map_pre[
                                    # para identificar esta accion en el map hay que computar su nombre completo, que es la concatenacoin del nombre completo de la regla, y el index de la accion
                                    join(
                                      "_",
                                      [
                                        value.rule_complete_name,
                                        i.action_index
                                      ]
                                    )
                                  ].fixed_response.message_body.local_file
                                )
                              :
                                (
                                  # si se ha indicado el contenido directamente, no se realizan mas calculos
                                  i.fixed_response.message_body.content != null ?
                                    i.fixed_response.message_body.content
                                  :
                                    # como ultima opcion se obtiene el contenido de un sitio web, a traves del data source http
                                    data.http.load_balancer_listener_fixed_response_rules_message_body_web_content[
                                      # para identificar esta accion en el map hay que computar su nombre completo, que es la concatenacoin del nombre completo de la regla, y el index de la accion
                                      join(
                                        "_",
                                        [
                                          value.rule_complete_name,
                                          i.action_index
                                        ]
                                      )
                                    ].response_body
                                )
                          ),
                          0,
                          1023
                        )
                      }
                    )
                  ]
                :
                  []
              )

              # se sobrescribe el valor de las acciones de tipo jwt_validation, que requieren más procesamiento 
              jwt_validation = (
                i.jwt_validation != null ?
                  [
                    merge(
                      i.jwt_validation,
                      {
                        claims = [
                          for j in i.jwt_validation.claims :
                          merge(
                            j,
                            {
                              # esta propiedad valdrá single-string si values es un array con una sola posicion, ó string-array si tiene más de una
                              format = (
                                length(j.values) > 1 ?
                                  "string-array"
                                :
                                  "single-string"
                              )
                            }
                          )
                        ]
                      }
                    )
                  ]
                :
                  []
              )
            }
          )
        ]

        # para hacer que las propiedades de transform sean proporcionadas adecuadamente a los bloques dinamicos en el recurso aws_lb_listener_rule, debemos averiguar a cuáles de los tipos de transform se les ha dado valor, y crear un bloque para cada uno de ellos
        transform = (
          can(keys(value.transform)) ?
            # en este array solamente habrá un bloque por cada regla de transformado a la que se haya dado valor en los valores de entrada
            [
              for i in keys(value.transform) :
              merge(
                # dentro de cada objeto se incluyen los nombres de todos los tipos de transform, pero solo aquel que tenga valor en cada caso tendrá un valor distinto a un array vacio
                {
                  for j in local.load_balancer_listener_rule_transform_types :
                  "${replace(j, "-", "_")}" => (
                    replace(j, "-", "_") == i ?
                      [
                        value.transform[replace(j, "-", "_")]
                      ]
                    :
                      []
                  )
                },
                # averiguar el tipo de transformado que se ha utilizado
                {
                  type = [
                    for j in local.load_balancer_listener_rule_transform_types :
                    j
                    if (
                      replace(j, "-", "_") == i
                    )
                  ][0]
                }
              )
              if (
                value.transform[i] != null
              )
            ]
          :
            []
        )

        tags = merge(
          (
            can(value.tags) ?
              value.tags
            :
              null
          ),
          {
            load_balancer_name = value.lb_name
            load_balancer_type = "application"
            
            listener_name = value.listener_name
            listener_complete_name = value.listener_complete_name

            rule_name = value.rule_name
            rule_complete_name = value.rule_complete_name

            priority = value.priority
          }
        )
      }
    )
    if (
      (
        ! value.is_default
      ) && (
        ! var.validate_only
      ) && (
        null_resource.pre_check_load_balancer_listener_rules_conditions_required_if_not_default_rule != null
      )
    )
  }

  ##################################################
  # LOAD BALANCER - LISTENERS - MAIN - NLB
  ##################################################

  # map donde aparecen los listeners para NLBs, con los objetos pulidos para ser procesados por el recurso aws_lb_listener, y ademas se contempla el validate_only
  network_load_balancer_listeners_map = (
    var.validate_only ?
      {}
    :
      {
        for key, value in local.__load_balancer_nlb_listeners_map :
        key => merge(
          value,
          {
            tls_options = (
              contains(
                local.load_balancer_listener_tls_options_protocol_required_values,
                value.protocol
              ) ? 
                merge(
                  value.tls_options,
                  {
                    # TODO cuando se implemente la posibilidad de crear un certificado en este modulo, sera necesario remodelar esta opcion
                    certificate = value.tls_options.certificate.existing.arn
                  }
                )
              :
                {
                  certificate = null
                  ssl_policy = null
                  alpn_policy = null
                }
            )

            # si a esta propiedad no se le ha dado valor, y el protocolo es uno de los permitidos, se comprueba si tiene valor, y en caso negativo se le da uno por defecto, en el resto de casos vale null
            tcp_idle_timeout_seconds = (
              contains(
                local.load_balancer_listener_tcp_idle_timeout_seconds_required_protocols,
                value.protocol
              ) ?
                coalesce(
                  value.tcp_idle_timeout_seconds,
                  350
                )
              :
                null
            )

            default_rule = merge(
              value.default_rule,
              {
                actions = [
                  for i in value.default_rule.actions :
                  merge(
                    i,
                    {
                      # dependiendo de la clase de accion que se haya declarado, el tipo será de una manera u otra
                      type = (
                        [ 
                          # para averiguar el tipo de regla que se ha decidido declarar, se recurre a un list donde aparecen los posibles tipos de regla a declarar en este tipo de LB, y se consulta si el bloque propio de cada tipo de regla tiene algun valor en esta acción (solo uno lo puede tener) 
                          for j in local.load_balancer_listener_rules_nlb_allowed_actions :
                          j                
                          if (
                            i[
                              replace(j, "-", "_")
                            ] != null
                          )
                        ][0]
                      )

                      order = (i.action_index + 1)
                    },
                    {
                      # se crea una propiedad con el nombre de cada tipo de accion, que o bien apunta a un array vacio en caso de que no se le haya dado valor, o ecapsula el valor en un array si se le ha dado valor
                      for j in local.load_balancer_listener_rules_nlb_allowed_actions :
                      "${replace(j, "-", "_")}" => (
                        i[replace(j, "-", "_")] != null ?
                          [
                            i[replace(j, "-", "_")]
                          ]
                        :
                          []
                      )
                    }
                  )
                ]
              }
            )

            tags = merge(
              value.tags,
              {
                load_balancer_name = value.lb_name
                load_balancer_type = "network"
                listener_name = value.listener_name
                listener_complete_name = value.listener_complete_name

                port = value.port
                protocol = value.protocol
              }
            )
          }
        )
      }
  )

  ##################################################
  # LOAD BALANCER - LISTENERS - RULES - FIXED RESPONSE - WEB CONTENT
  ##################################################

  # map donde las claves son los nombres de las reglas de listeners de ALBs, de tipo fixed-response, que utilizan el metodo web_content para obtener el contenido del message_body. Apuntan a objetos pulidos para ser procesados por los data source http, que obtienen el contenido de los sitios web indicados en los valores de entrada
  load_balancer_listener_fixed_response_rules_message_body_web_content_map = {
    for key, value in local.__load_balancer_listeners_fixed_response_actions_map :
    key => merge(
      value,
      {
        web_content = merge(
          value.fixed_response.message_body.web_content,
          {
            # estas opciones solo deben tener valor cuando el protocolo de la url es https
            https_options = (
              can(regex(
                local.load_balancer_listener_rule_fixed_response_message_body_web_content_secure_url_regex,
                value.fixed_response.message_body.web_content.url
              )) ?
                # si en los valores de entrada no se ha dado valor a este bloque, insertamos losv alores por defecto
                coalesce(
                  value.fixed_response.message_body.web_content.https_options,
                  {
                    insecure = false
                    ca_cert_pem = null
                    client_cert_pem = null
                    client_key_pem = null
                  }                  
                )
              :
                {
                  insecure = null
                  ca_cert_pem = null
                  client_cert_pem = null
                  client_key_pem = null
                } 
            )
          }
        )
      }
    ) 
    if (
      value.fixed_response.message_body.web_content != null
    )
  }
}