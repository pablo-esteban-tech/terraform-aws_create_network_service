##################################################
# TARGET GROUP - TARGET CONFIG
##################################################
 
resource "null_resource" "pre_check_target_group_target_config_protocol_value" {
  depends_on = [ 
    null_resource.pre_check_target_group_one_attachment_to_lb_per_tg
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in var.target_group_config : 
          false 
          if (
            ! contains(
              local.target_group_target_config_protocol_allowed_values,
              value.target_config.protocol
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Target Groups, en su propiedad target_config.protocol , se ha indicado un valor no permitido. Los valores permitidos son: ${join(",",local.target_group_target_config_protocol_allowed_values)} ."
    }
  }
}

resource "null_resource" "pre_check_nlb_target_group_target_config_protocol_value" {
  depends_on = [ 
    null_resource.pre_check_target_group_target_config_protocol_value
  ]
  
  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in local.__target_groups_objects_linked_to_nlb_map : 
          false 
          if (
            ! contains(
              local.nlb_target_group_target_config_protocol_allowed_values,
              value.target_config.protocol
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Target Groups asociados a un NLB, en su propiedad target_config.protocol , se ha indicado un valor no permitido. Los valores permitidos son: ${join(",",local.nlb_target_group_target_config_protocol_allowed_values)} ."
    }
  }
}

resource "null_resource" "pre_check_alb_target_group_target_config_protocol_value" {
  depends_on = [ 
    null_resource.pre_check_nlb_target_group_target_config_protocol_value
  ]
  
  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in local.__target_groups_objects_linked_to_alb_map : 
          false 
          if (
            ! contains(
              local.alb_target_group_target_config_protocol_allowed_values,
              value.target_config.protocol
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Target Groups asociados a un ALB, en su propiedad target_config.protocol , se ha indicado un valor no permitido. Los valores permitidos son: ${join(",",local.alb_target_group_target_config_protocol_allowed_values)} ."
    }
  }
}

resource "null_resource" "pre_check_target_group_target_config_port_value" {
  depends_on = [ 
    null_resource.pre_check_alb_target_group_target_config_protocol_value
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in var.target_group_config : 
          false 
          if (
            (
              value.target_config.instance_port < 1
            ) || (
              value.target_config.instance_port > 65536
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Target Groups, en su propiedad target_config.instance_port , se ha indicado un valor no permitido. Debe ser un número entre 1 y 65536."
    }
  }
}

resource "null_resource" "pre_check_target_group_target_config_control_port_value_only_if_linked_to_alb" {
  depends_on = [ 
    null_resource.pre_check_target_group_target_config_port_value
  ]
  
  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in local.__target_groups_objects_linked_to_nlb_map : 
          false 
          if (
            value.target_config.control_port != null
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Target Groups, se ha dado valor a su propiedad target_config.control_port indebidamente. Esta propiedad solo puede tener valor en caso de Target Groups que estén vinculados a Application Load Balancers."
    }
  }
}

resource "null_resource" "pre_check_target_group_target_config_control_port_value" {
  depends_on = [ 
    null_resource.pre_check_target_group_target_config_control_port_value_only_if_linked_to_alb
  ]
  
  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in local.__target_groups_objects_linked_to_alb_map : 
          false 
          if (
            (
              value.target_config.control_port != null
            ) && (
              (
                value.target_config.control_port < 1
              ) || (
                value.target_config.control_port > 65536
              )
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Target Groups, se ha dado un valor incorrecto a la propiedad target_config.control_port. Debe ser un número entre 1 y 65536."
    }
  }
}

##################################################
# TARGET GROUP - TARGET CONFIG - HEALTH CHECK
##################################################

resource "null_resource" "pre_check_target_group_target_config_health_check_protocol_value" {
  depends_on = [ 
    null_resource.pre_check_target_group_target_config_control_port_value
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in var.target_group_config : 
          false 
          if (
            ! contains(
              local.target_group_target_config_health_check_protocol_allowed_values,
              value.target_config.health_check.protocol
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Target Groups, en su propiedad target_config.health_check.protocol , se ha indicado un valor no permitido. Los valores permitidos son: ${join(",",local.target_group_target_config_health_check_protocol_allowed_values)} ."
    }
  }
}

resource "null_resource" "pre_check_target_group_linked_to_alb_target_config_health_check_protocol_value" {
  depends_on = [ 
    null_resource.pre_check_target_group_target_config_health_check_protocol_value
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in local.__target_groups_objects_linked_to_alb_map : 
          false 
          if (
            ! contains(
              local.alb_target_group_target_config_health_check_protocol_allowed_values,
              value.target_config.health_check.protocol
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Target Groups enlazados a ALBs, en su propiedad target_config.health_check.protocol , se ha indicado un valor no permitido. Los valores permitidos son: ${join(",",local.alb_target_group_target_config_health_check_protocol_allowed_values)} ."
    }
  }
}

resource "null_resource" "pre_check_target_group_linked_to_nlb_target_config_health_check_protocol_value" {
  depends_on = [ 
    null_resource.pre_check_target_group_linked_to_alb_target_config_health_check_protocol_value
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in local.__target_groups_objects_linked_to_nlb_map : 
          false 
          if (
            ! contains(
              local.nlb_target_group_target_config_health_check_protocol_allowed_values,
              value.target_config.health_check.protocol
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Target Groups enlazados a NLBs, en su propiedad target_config.health_check.protocol , se ha indicado un valor no permitido. Los valores permitidos son: ${join(",",local.nlb_target_group_target_config_health_check_protocol_allowed_values)} ."
    }
  }
}

resource "null_resource" "pre_check_target_group_target_config_health_check_port_value" {
  depends_on = [ 
    null_resource.pre_check_target_group_linked_to_nlb_target_config_health_check_protocol_value
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in var.target_group_config : 
          false 
          if (
            (
              value.target_config.health_check.port != "traffic-port"
            ) && (
              (
                tonumber(value.target_config.health_check.port) < 1
              ) || (
                tonumber(value.target_config.health_check.port) > 65536
              )
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Target Groups, en su propiedad target_config.health_check.port , se ha indicado un valor no permitido. Debe ser un número (en una string) entre 1 y 65536, o la string traffic-port, indicando que se obtiene el valor introducido en target_config.instance_port ."
    }
  }
}

resource "null_resource" "pre_check_target_group_target_config_health_check_healthy_threshold_value" {
  depends_on = [ 
    null_resource.pre_check_target_group_target_config_health_check_port_value
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in var.target_group_config : 
          false 
          if (
            (
              value.target_config.health_check.healthy_threshold < 2
            ) || (
              value.target_config.health_check.healthy_threshold > 10
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Target Groups, en su propiedad target_config.health_check.healthy_threshold , se ha indicado un valor no permitido. Debe ser un número entre 2 y 10."
    }
  }
}

resource "null_resource" "pre_check_target_group_target_config_health_check_unhealthy_threshold_value" {
  depends_on = [ 
    null_resource.pre_check_target_group_target_config_health_check_healthy_threshold_value
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in var.target_group_config : 
          false 
          if (
            (
              value.target_config.health_check.unhealthy_threshold < 2
            ) || (
              value.target_config.health_check.unhealthy_threshold > 10
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Target Groups, en su propiedad target_config.health_check.unhealthy_threshold , se ha indicado un valor no permitido. Debe ser un número entre 2 y 10."
    }
  }
}

resource "null_resource" "pre_check_target_group_target_config_health_check_interval_value" {
  depends_on = [ 
    null_resource.pre_check_target_group_target_config_health_check_unhealthy_threshold_value
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in var.target_group_config : 
          false 
          if (
            (
              value.target_config.health_check.interval < 5
            ) || (
              value.target_config.health_check.interval > 300
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Target Groups, en su propiedad target_config.health_check.interval , se ha indicado un valor no permitido. Debe ser un número entre 5 y 300."
    }
  }
}

resource "null_resource" "pre_check_target_group_target_config_health_check_timeout_value" {
  depends_on = [ 
    null_resource.pre_check_target_group_target_config_health_check_interval_value
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in var.target_group_config : 
          false 
          if (
            (
              value.target_config.health_check.timeout < 2
            ) || (
              value.target_config.health_check.timeout > 120
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Target Groups, en su propiedad target_config.health_check.timeout , se ha indicado un valor no permitido. Debe ser un número entre 2 y 120."
    }
  }
}

resource "null_resource" "pre_check_target_group_target_config_health_check_timeout_less_than_interval" {
  depends_on = [ 
    null_resource.pre_check_target_group_target_config_health_check_timeout_value
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in var.target_group_config : 
          false 
          if (
            value.target_config.health_check.timeout >= value.target_config.health_check.interval
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Target Groups, en su propiedad target_config.health_check.timeout , se ha indicado un valor no permitido. Debe ser un número menor al facilitado en target_config.health_check.interval ."
    }
  }
}

resource "null_resource" "pre_check_target_group_target_config_health_check_matcher_only_on_required_protocol_values" {
  depends_on = [ 
    null_resource.pre_check_target_group_target_config_health_check_timeout_less_than_interval
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in var.target_group_config : 
          false 
          if (
            (
              value.target_config.health_check.matcher != null
            ) && (
              ! contains(
                local.target_group_target_config_health_check_matcher_path_protocol_required_values,
                value.target_config.health_check.protocol
              )
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Target Groups, en su propiedad target_config.health_check.matcher , se le ha dado valor cuando la propiedad target_config.health_check.protocol no tiene un valor adecuado. Para que target_config.health_check.matcher tenga valor, target_config.health_check.protocol debe tener uno de los siguientes valores: ${join(",", local.target_group_target_config_health_check_matcher_path_protocol_required_values)} ."
    }
  }
}

resource "null_resource" "pre_check_target_group_target_config_health_check_path_only_on_required_protocol_values" {
  depends_on = [ 
    null_resource.pre_check_target_group_target_config_health_check_matcher_only_on_required_protocol_values
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in var.target_group_config : 
          false 
          if (
            (
              value.target_config.health_check.path != null
            ) && (
              ! contains(
                local.target_group_target_config_health_check_matcher_path_protocol_required_values,
                value.target_config.health_check.protocol
              )
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Target Groups, en su propiedad target_config.health_check.path , se le ha dado valor cuando la propiedad target_config.health_check.protocol no tiene un valor adecuado. Para que target_config.health_check.path tenga valor, target_config.health_check.protocol debe tener uno de los siguientes valores: ${join(",", local.target_group_target_config_health_check_matcher_path_protocol_required_values)} ."
    }
  }
}

resource "null_resource" "pre_check_target_group_target_config_health_check_target_health_state_only_whith_nlb" {
  depends_on = [ 
    null_resource.pre_check_target_group_target_config_health_check_path_only_on_required_protocol_values
  ]
  
  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in local.__target_groups_objects_linked_to_alb_map : 
          false 
          if (
            value.target_config.health_check.target_health_state != null
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Target Groups, se ha dado valor a su propiedad target_config.health_check.target_health_state indebidamente. Esta propiedad solo puede tener valor en caso de Target Groups que estén vinculados a Network Load Balancers."
    }
  }
}

resource "null_resource" "pre_check_target_group_target_config_health_check_target_health_state_only_whith_certain_protocols" {
  depends_on = [ 
    null_resource.pre_check_target_group_target_config_health_check_target_health_state_only_whith_nlb
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in var.target_group_config : 
          false 
          if (
            (
              value.target_config.health_check.target_health_state != null
            ) && (
              ! contains(
                local.target_group_target_config_health_check_health_state_protocol_required_values,
                value.target_config.protocol
              )
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Target Groups, se ha dado valor al objeto target_config.health_check.target_health_state de manera indebida. El objeto solo debe tener valor cuando target_config.protocol tiene uno de los siguientes valores: ${join(",",local.target_group_target_config_health_check_health_state_protocol_required_values)} ."
    }
  }
}

resource "null_resource" "pre_check_target_group_target_config_health_check_unhealthy_draining_interval_only_when_unhealthy_connection_termination_disabled" {
  depends_on = [ 
    null_resource.pre_check_target_group_target_config_health_check_target_health_state_only_whith_certain_protocols
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in var.target_group_config : 
          false 
          if (
            (
              value.target_config.health_check.target_health_state != null
            ) && (
              value.target_config.health_check.target_health_state.unhealthy_draining_interval != null
            ) && (
              value.target_config.health_check.target_health_state.enable_unhealthy_connection_termination
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Target Groups, se ha dado valor a la propiedad target_config.health_check.target_health_state.unhealthy_draining_interval de manera indebida. Solo debe tener valor cuando value.target_config.health_check.target_health_state.enable_unhealthy_connection_termination vale false."
    }
  }
}

resource "null_resource" "pre_check_target_group_target_config_health_check_unhealthy_draining_interval_value" {
  depends_on = [ 
    null_resource.pre_check_target_group_target_config_health_check_unhealthy_draining_interval_only_when_unhealthy_connection_termination_disabled
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in var.target_group_config : 
          false 
          if (
            (
              value.target_config.health_check.target_health_state != null
            ) && (
              value.target_config.health_check.target_health_state.unhealthy_draining_interval != null
            ) && (
              (
                value.target_config.health_check.target_health_state.unhealthy_draining_interval < 0
              ) || (
                value.target_config.health_check.target_health_state.unhealthy_draining_interval > 360000
              )
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Target Groups, en su propiedad target_config.health_check.target_health_state.unhealthy_draining_interval , se ha indicado un valor no permitido. Debe ser un número entre 0 y 360000."
    }
  }
}

##################################################
# TARGET GROUP - TARGET CONFIG - ATTACHMENT - INSTANCES
##################################################

resource "null_resource" "pre_check_target_group_target_config_attachment_instances_id_unique" {
  depends_on = [ 
    null_resource.pre_check_target_group_target_config_health_check_unhealthy_draining_interval_value
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in var.target_group_config : 
          false 
          if (
            (
              value.target_config.attachment.instances != null
            ) && (
              length(keys(value.target_config.attachment.instances)) > 0
            ) && (
              length([
                for key_inst, value_inst in value.target_config.attachment.instances : 
                value_inst.id
              ]) != length(toset([
                for key_inst, value_inst in value.target_config.attachment.instances : 
                value_inst.id
              ]))
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Target Groups, en el map target_config.attachment.instances se han proporcionado varios objetos con la propiedad id repetida. Esta propiedad debe ser única dentro del mismo map."
    }
  }
}

resource "null_resource" "pre_check_target_group_target_config_attachment_instances_port_value" {
  depends_on = [ 
    null_resource.pre_check_target_group_target_config_attachment_instances_id_unique
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in var.target_group_config : 
          [
            for key_inst, value_inst in value.target_config.attachment.instances :
            false 
            if (
              (
                value_inst.port != null
              ) && (
                (
                  value_inst.port != "target_instance_port"
                ) && (
                  can(tonumber(value_inst.port)) ?
                    (
                      (
                        tonumber(value_inst.port) < 1
                      ) || (
                        tonumber(value_inst.port) > 65536
                      )
                    )
                  :
                    true
                )
              )
            )
          ] 
          if (
            (
              value.target_config.attachment.instances != null
            )
          )
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Target Groups, en alguno de los objetos del map target_config.attachment.instances se ha indicado un valor inválido para la propiedad port. Debe ser o bien la string target_instance_port , indicando que el puerto a utilizar es igual al indicado en target_config.instance_port , o bien un número (encapsulado en una string) entre 1 y 65536."
    }
  }
}


##################################################
# TARGET GROUP - TARGET CONFIG - ATTACHMENT - ASG
##################################################

resource "null_resource" "pre_check_target_group_target_config_attachment_asg_names_valid" {
  depends_on = [ 
    null_resource.pre_check_target_group_target_config_attachment_instances_port_value
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in var.target_group_config : 
          [
            for i in value.target_config.attachment.autoscaling_groups :
            false 
            if (
              ! contains(
                keys(var.auto_scaling_config),
                i
              )
            )
          ] 
          if (
            (
              value.target_config.attachment.autoscaling_groups != null
            ) && (
              length(value.target_config.attachment.autoscaling_groups) > 0
            )
          )
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Target Groups, se ha indicado algun nombre en el list target_config.attachment.autoscaling_groups que no coincide con nombres de Autoscaling Groups declarados en var.auto_scaling_config ."
    }
  }
}