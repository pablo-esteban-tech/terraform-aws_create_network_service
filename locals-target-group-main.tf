locals {
  ##################################################
  # TARGET GROUP - NLB - MAIN
  ##################################################

  # map donde solamente aparecen los target groups asociados a un NLB, con los objetos preparados para ser procesados por los recursos del provider AWS
  target_groups_linked_to_nlb_map = (
    # este valor local debe ser procesado tras haberse ejecutado este pre check
    null_resource.pre_check_load_balancer_network_at_least_one_subnet != null ?
      {
        for key, value in local.__target_groups_objects_linked_to_nlb_map :
        key => merge(
          value,
          {
            # obtenemos el ID de la VPC a partir de la primera subred del LB al que el TG está enlazado. Usamos la 1era subred, pero podriamos usar cualquiera, porque todas deben estar en la misma 
            vpc_id = value.linked_lb_config.network_config.subnets[
              keys(value.linked_lb_config.network_config.subnets)[0]
            ].vpc_id

            target_config = merge(
              value.target_config,
              {
                target_type = "instance"

                health_check = merge(
                  value.target_config.health_check,
                  {
                    # si se ha dado valor a la propiedad se obtiene dicho valor, si no, dependiendo del protocolo de los health checks se lo deja valiendo null, o se le da un valor por defecto
                    matcher = (
                      value.target_config.health_check.matcher != null ?
                        value.target_config.health_check.matcher
                      :
                        # si el valor de entrada es null, y el protocolo de los health checks es HTTP ó HTTPS, se pone un valor por defecto, si no se deja valiendo null
                        (
                          contains(
                            local.target_group_target_config_health_check_matcher_path_protocol_required_values,
                            value.target_config.health_check.protocol
                          ) ?
                            "200"
                          :
                            null
                        )
                    )

                    # si se ha dado valor a la propiedad se obtiene dicho valor, si no, dependiendo del protocolo de los health checks se lo deja valiendo null, o se le da un valor por defecto
                    path = (
                      value.target_config.health_check.path != null ?
                        value.target_config.health_check.path
                      :
                        # si el valor de entrada es null, y el protocolo de los health checks es HTTP ó HTTPS, se pone un valor por defecto, si no se deja valiendo null
                        (
                          contains(
                            local.target_group_target_config_health_check_matcher_path_protocol_required_values,
                            value.target_config.health_check.protocol
                          ) ?
                            "/"
                          :
                            null
                        )
                    )

                    # este objeto es proporcionado a un bloque dinamico, y como en los valores de entrada puede valer null, debemos encapsular el valor en un array
                    target_health_state = (
                      value.target_config.health_check.target_health_state != null ?
                        [
                          value.target_config.health_check.target_health_state
                        ]
                      :
                        []
                    )
                  }
                )

                attachment = merge(
                  value.target_config.attachment,
                  {
                    instances = {
                      for key_inst, value_inst in value.target_config.attachment.instances :
                      key_inst => {
                        id = value_inst.id

                        port = tonumber(
                          # si la propiedad port vale "target_instance_port" se obtiene el valor del puerto definido para recibir trafico en la config del TG
                          (
                            value_inst.port == "target_instance_port" ?
                              value.target_config.instance_port
                            :
                              value_inst.port
                          )
                        )

                        instance_name = key_inst
                        target_group_name = key
                      }
                    }

                    autoscaling_groups = [
                      for i in coalesce(
                        value.target_config.attachment.autoscaling_groups,
                        []
                      ) :
                        {
                          auto_scaling_group_name = i 
                          target_group_name = key
                          type = "elbv2"
                        }
                    ]
                  }
                )
              }
            )

            load_balancing_config = merge(
              value.load_balancing_config,
              {
                stickiness = merge(
                  value.load_balancing_config.stickiness,
                  {
                    # en el caso de NLBs este es el unico valor que type puede tener, pero usamos coalesce por ser mas respetuoso con el input del usuario, y por si en algun momento se añaden más modos
                    type = coalesce(
                      value.load_balancing_config.stickiness.type,
                      "source_ip"
                    )

                    # en el caso de TGs asociados a NLBs, cookie_duration siempre va a valer null
                    cookie_duration = null

                    # en el caso de TGs asociados a NLBs, cookie_name siempre va a valer null
                    cookie_name = null
                  }
                )
              }
            )

            tags = merge(
              value.tags,
              {
                Name = key
                
                load_balancer_type_attached = "application"
                load_balancer_name = value.linked_lb

                vpc_id = value.linked_lb_config.network_config.subnets[
                  keys(value.linked_lb_config.network_config.subnets)[0]
                ].vpc_id

                protocol = value.target_config.protocol
                instance_port = value.target_config.instance_port

                health_check_enabled = value.target_config.health_check.enabled
                health_check_protocol = value.target_config.health_check.protocol
                health_check_port = value.target_config.health_check.port
                health_check_interval = value.target_config.health_check.interval

                attached_instances_names = join(
                  ",",
                  keys(value.target_config.attachment.instances)
                )

                attached_auto_scaling_groups_names = (
                  value.target_config.attachment.autoscaling_groups != null ?
                    join(
                      ",",
                      value.target_config.attachment.autoscaling_groups
                    )
                  :
                    ""
                )

                stickiness_enabled = value.load_balancing_config.stickiness.enabled
                stickiness_type = value.load_balancing_config.stickiness.type
              }
            )
          }
        )
      }
    :
      null
  )

  ##################################################
  # TARGET GROUP - ALB - MAIN
  ##################################################

  # map donde solamente aparecen los target groups asociados a un ALB, con los objetos preparados para ser prodcesados por los recursos del provider AWS
  target_groups_linked_to_alb_map = (
    # este valor local debe ser procesado tras haberse ejecutado este pre check
    null_resource.pre_check_load_balancer_network_at_least_one_subnet != null ?
      {
        for key, value in local.__target_groups_objects_linked_to_alb_map :
        key => merge(
          value,
          {
            # obtenemos el ID de la VPC a partir de la primera subred del LB al que el TG está enlazado. Usamos la 1era subred, pero podriamos usar cualquiera, porque todas deben estar en la misma 
            vpc_id = value.linked_lb_config.network_config.subnets[
              keys(value.linked_lb_config.network_config.subnets)[0]
            ].vpc_id

            target_config = merge(
              value.target_config,
              {
                target_type = "instance"
                
                health_check = merge(
                  value.target_config.health_check,
                  {
                    # si se ha dado valor a la propiedad se obtiene dicho valor, si no, se le da un valor por defecto
                    matcher = (
                      value.target_config.health_check.matcher != null ?
                        value.target_config.health_check.matcher
                      :
                        "200"
                    )

                    # si se ha dado valor a la propiedad se obtiene dicho valor, si no, se le da un valor por defecto
                    path = (
                      value.target_config.health_check.path != null ?
                        value.target_config.health_check.path
                      :
                        "/"
                    )

                    # este objeto es proporcionado a un bloque dinamico, y como en los TGs enlazados a ALBs no va a tener valor nunca, se entrega un array vacio para que el bloque dinámico no de ninguna vuelta
                    target_health_state = []
                  }
                )

                attachment = merge(
                  value.target_config.attachment,
                  {
                    instances = {
                      for key_inst, value_inst in value.target_config.attachment.instances :
                      key_inst => {
                        id = value_inst.id

                        port = tonumber(
                          # si la propiedad port vale "target_instance_port" se obtiene el valor del puerto definido para recibir trafico en la config del TG
                          (
                            value_inst.port == "target_instance_port" ?
                              value.target_config.instance_port
                            :
                              value_inst.port
                          )
                        )

                        instance_name = key_inst
                        target_group_name = key
                      }
                    }

                    autoscaling_groups = [
                      for i in coalesce(
                        value.target_config.attachment.autoscaling_groups,
                        []
                      ) :
                        {
                          auto_scaling_group_name = i 
                          target_group_name = key
                          type = "elbv2"
                        }
                    ]
                  }
                )
              }
            )

            load_balancing_config = merge(
              value.load_balancing_config,
              {
                # esta propieded solo debe tener valor para TGs asociados a ALBs, y en ese caso, si en los valores de entrada vale null, el valor por defecto es round_robin
                load_balancing_algorithm_type = coalesce(
                  value.load_balancing_config.load_balancing_algorithm_type,
                  "round_robin"
                )

                # esta propieded solo debe tener valor para TGs asociados a ALBs, y si load_balancing_algorithm_type vale weighted_random
                load_balancing_anomaly_mitigation = (
                  (
                    (
                      value.load_balancing_config.load_balancing_algorithm_type != null 
                    ) && (
                      value.load_balancing_config.load_balancing_algorithm_type == "weighted_random"
                    )
                  ) ?
                    # si vale null en los valores de entrada, y load_balancing_algorithm_type vale weighted_random, el valor por defecto es "off"
                    coalesce(
                      value.load_balancing_config.load_balancing_anomaly_mitigation,
                      "off"
                    )
                  :
                    null
                )

                stickiness = merge(
                  value.load_balancing_config.stickiness,
                  {
                    # en el caso de ALBs, damos el valor app_cookie por defecto
                    type = coalesce(
                      value.load_balancing_config.stickiness.type,
                      "app_cookie"
                    )

                    # si el tipo de stickiness configurado es lb_cookie, y a cookie_duration no se le da valor, se le debe dar 86400 por defecto, si type vale otra cosa, este valor debe ser null
                    cookie_duration = (
                      (
                        value.load_balancing_config.stickiness.type == "lb_cookie"
                      ) ?
                        coalesce(
                          value.load_balancing_config.stickiness.cookie_duration,
                          86400
                        )
                      :
                        null
                    )

                    # si el tipo de stickiness configurado es app_cookie, cookie_name debe tener valor (comprobado en los pre checks), de lo contrario debe ser null
                    cookie_name = (
                      (
                        value.load_balancing_config.stickiness.type == "app_cookie"
                      ) ?
                        value.load_balancing_config.stickiness.cookie_name
                      :
                        null
                    )
                  }
                )
              }
            )

            tags = merge(
              value.tags,
              {
                Name = key
                
                load_balancer_type_attached = "application"
                load_balancer_name = value.linked_lb

                vpc_id = value.linked_lb_config.network_config.subnets[
                  keys(value.linked_lb_config.network_config.subnets)[0]
                ].vpc_id

                protocol = value.target_config.protocol
                instance_port = value.target_config.instance_port

                slow_start = value.load_balancing_config.slow_start

                control_port = value.target_config.control_port

                health_check_enabled = value.target_config.health_check.enabled
                health_check_protocol = value.target_config.health_check.protocol
                health_check_port = value.target_config.health_check.port
                health_check_interval = value.target_config.health_check.interval

                attached_instances_names = join(
                  ",",
                  keys(value.target_config.attachment.instances)
                )

                attached_auto_scaling_groups_names = (
                  value.target_config.attachment.autoscaling_groups != null ?
                    join(
                      ",",
                      value.target_config.attachment.autoscaling_groups
                    )
                  :
                    ""
                )

                load_balancing_algorithm_type = value.load_balancing_config.load_balancing_algorithm_type

                stickiness_enabled = value.load_balancing_config.stickiness.enabled
                stickiness_type = value.load_balancing_config.stickiness.type
              }
            )
          }
        )
      }
    :
      null
  )

  ##################################################
  # TARGET GROUP - MAIN
  ##################################################
 
  # map donde aparecen todos los target groups, con sus objetos pulidos para procesamiento con provider AWS, ademas se añaden etiquetas
  target_groups_main_map = (
    var.validate_only ?
      {}
    :
      {
        for key, value in merge(
          local.target_groups_linked_to_nlb_map, 
          local.target_groups_linked_to_alb_map
        ) :
        key => merge(
          value,
          {
            tags = merge(
              value.tags,
              {
                created_on = time_static.target_group_creation[key].rfc3339
                modified_on = time_static.target_group_modification[key].rfc3339
              }
            )
          }
        )
      }
  )

  ##################################################
  # TARGET GROUP - TARGET CONFIG - ATTACHMENT - INSTANCES
  ##################################################

  # map donde aparecen las instancias enlazadas a target groups, en una jerarquia plana, es decir, no estan organizadas por target group
  # las claves del map son una concatenacion del nombre del target group, y la instancia
  target_groups_instances_attached = merge([
    for key, value in local.target_groups_main_map :
    {
      for key_inst, value_inst in value.target_config.attachment.instances :
      "${join(
        "_",
        [
          key,
          key_inst
        ]
      )}" => value_inst
    }
  ]...)

  ##################################################
  # TARGET GROUP - TARGET CONFIG - ATTACHMENT - ASG
  ##################################################

  # map donde aparecen las instancias enlazadas a target groups, en una jerarquia plana, es decir, no estan organizadas por target group
  # las claves del map son una concatenacion del nombre del target group, y la instancia
  target_groups_asg_attachment = merge([
    for key, value in local.target_groups_main_map :
    {
      for i in value.target_config.attachment.autoscaling_groups :
      "${join(
        "_",
        [
          key,
          i.auto_scaling_group_name
        ]
      )}" => i
    }
  ]...)
}