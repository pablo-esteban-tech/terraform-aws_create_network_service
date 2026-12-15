##################################################
# TARGET GROUP - LOAD BALANCER CONFIG
##################################################

resource "null_resource" "pre_check_target_group_lb_config_load_balancing_algorithm_type_only_with_alb" {
  depends_on = [ 
    null_resource.pre_check_target_group_one_attachment_to_lb_per_tg
  ]
  
  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in local.__target_groups_objects_linked_to_nlb_map : 
          false 
          if (
            value.load_balancing_config.load_balancing_algorithm_type != null
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Target Groups, se ha dado valor a su propiedad load_balancing_config.load_balancing_algorithm_type indebidamente. Esta propiedad solo puede tener valor en caso de Target Groups que estén vinculados a Application Load Balancers."
    }
  }
}

resource "null_resource" "pre_check_target_group_lb_config_load_balancing_algorithm_type_value" {
  depends_on = [ 
    null_resource.pre_check_target_group_lb_config_load_balancing_algorithm_type_only_with_alb
  ]
  
  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in var.target_group_config : 
          false 
          if (
            (
              value.load_balancing_config.load_balancing_algorithm_type != null
            ) && (
              ! contains(
                local.target_group_lb_config_load_balancing_algorithm_type_allowed_values,
                value.load_balancing_config.load_balancing_algorithm_type
              )
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Target Groups, en su propiedad load_balancing_config.load_balancing_algorithm_type , se ha indicado un valor no permitido. Los valores permitidos son: ${join(",",local.target_group_lb_config_load_balancing_algorithm_type_allowed_values)} ."
    }
  }
}

resource "null_resource" "pre_check_target_group_lb_config_load_balancing_anomaly_mitigation_only_when_lb_algorithm_is_weighted_random" {
  depends_on = [ 
    null_resource.pre_check_target_group_lb_config_load_balancing_algorithm_type_value
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in var.target_group_config : 
          false 
          if (
            (
              (
                value.load_balancing_config.load_balancing_anomaly_mitigation != null
              ) && (
                value.load_balancing_config.load_balancing_algorithm_type != null
              ) && (
                value.load_balancing_config.load_balancing_algorithm_type != "weighted_random"
              )
            ) || (
              (
                value.load_balancing_config.load_balancing_anomaly_mitigation != null
              ) && (
                value.load_balancing_config.load_balancing_algorithm_type == null
              )
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Target Groups, su propiedad load_balancing_config.load_balancing_anomaly_mitigation , solo debe tener valor cuando load_balancing_config.load_balancing_algorithm_type tiene el valor weighted_random ."
    }
  }
}

resource "null_resource" "pre_check_target_group_lb_config_load_balancing_anomaly_mitigation_value" {
  depends_on = [ 
    null_resource.pre_check_target_group_lb_config_load_balancing_anomaly_mitigation_only_when_lb_algorithm_is_weighted_random
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in var.target_group_config : 
          false 
          if (
            (
              value.load_balancing_config.load_balancing_anomaly_mitigation != null
            ) && (
              ! contains(
                local.target_group_lb_config_load_balancing_anomaly_mitigation_allowed_values,
                value.load_balancing_config.load_balancing_anomaly_mitigation
              )
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Target Groups, en su propiedad load_balancing_config.load_balancing_anomaly_mitigation , se ha indicado un valor no permitido. Los valores permitidos son: ${join(",",local.target_group_lb_config_load_balancing_anomaly_mitigation_allowed_values)} ."
    }
  }
}

resource "null_resource" "pre_check_target_group_load_balancing_config_slow_start_only_on_alb_attached" {
  depends_on = [ 
    null_resource.pre_check_target_group_lb_config_load_balancing_anomaly_mitigation_value
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in var.target_group_config : 
          false 
          if (
            (
              value.load_balancing_config.slow_start != null
            ) && (
              ! contains(
                keys(local.__target_groups_objects_linked_to_alb_map),
                key
              )
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Target Groups, se ha dado valor a su propiedad load_balancing_config.slow_start indebidamente. Esta propiedad solo debe tener valor para Target Groups enlazados a Application Load Balancers."
    }
  }
}

resource "null_resource" "pre_check_target_group_load_balancing_config_slow_start_only_on_algorithm_round_robin" {
  depends_on = [ 
    null_resource.pre_check_target_group_load_balancing_config_slow_start_only_on_alb_attached
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in var.target_group_config : 
          false 
          if (
            (
              value.load_balancing_config.slow_start != null
            ) && (
              value.load_balancing_config.load_balancing_algorithm_type != "round_robin"
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Target Groups, se ha dado valor a su propiedad load_balancing_config.slow_start indebidamente. Esta propiedad solo debe tener valor cuando load_balancing_config.load_balancing_algorithm_type vale round_robin ."
    }
  }
}

resource "null_resource" "pre_check_target_group_lb_config_slow_start_value" {
  depends_on = [ 
    null_resource.pre_check_target_group_load_balancing_config_slow_start_only_on_algorithm_round_robin
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in var.target_group_config : 
          false 
          if (
            (
              value.load_balancing_config.slow_start != null
            ) && (
              value.load_balancing_config.slow_start != 0
            ) && (
              (
                value.load_balancing_config.slow_start < 30
              ) || (
                value.load_balancing_config.slow_start > 900
              )
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Target Groups, en su propiedad load_balancing_config.slow_start , se ha indicado un valor no permitido. Debe ser un número cuyo valor sea o bien 0, o bien comprendido entre 30 y 900."
    }
  }
}

##################################################
# TARGET GROUP - LOAD BALANCER CONFIG - DNS FAILOVER
##################################################

resource "null_resource" "pre_check_target_group_lb_config_dns_failover_healthy_targets_count_exclusive_with_percentage" {
  depends_on = [ 
    null_resource.pre_check_target_group_lb_config_slow_start_value
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in var.target_group_config : 
          false 
          if (
            (
              value.load_balancing_config.dns_failover.minimum_healthy_targets_count != null
            ) && (
              value.load_balancing_config.dns_failover.minimum_healthy_targets_percentage != null
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Target Groups, en su objeto load_balancing_config.dns_failover , se ha dado valor a ambas propiedades minimum_healthy_targets_count y minimum_healthy_targets_percentage . No deben tener valor ambas a la vez. "
    }
  }
}

resource "null_resource" "pre_check_target_group_lb_config_dns_failover_healthy_targets_count_value" {
  depends_on = [ 
    null_resource.pre_check_target_group_lb_config_dns_failover_healthy_targets_count_exclusive_with_percentage
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in var.target_group_config : 
          false 
          if (
            (
              value.load_balancing_config.dns_failover.minimum_healthy_targets_count != null
            ) && (
              value.load_balancing_config.dns_failover.minimum_healthy_targets_count != "off"
            ) && (
              can(tonumber(value.load_balancing_config.dns_failover.minimum_healthy_targets_count)) ?
                tonumber(value.load_balancing_config.dns_failover.minimum_healthy_targets_count) < 0
              : 
                true
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Target Groups, su propiedad load_balancing_config.dns_failover.minimum_healthy_targets_count no tiene un valor correcto. Debe valer o bien off o bien un número positivo."
    }
  }
}

resource "null_resource" "pre_check_target_group_lb_config_dns_failover_healthy_targets_percentage_value" {
  depends_on = [ 
    null_resource.pre_check_target_group_lb_config_dns_failover_healthy_targets_count_value
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in var.target_group_config : 
          false 
          if (
            (
              value.load_balancing_config.dns_failover.minimum_healthy_targets_percentage != null
            ) && (
              value.load_balancing_config.dns_failover.minimum_healthy_targets_percentage != "off"
            ) && (
              can(tonumber(value.load_balancing_config.dns_failover.minimum_healthy_targets_percentage)) ?
                (
                  tonumber(value.load_balancing_config.dns_failover.minimum_healthy_targets_percentage) < 0
                ) || (
                  tonumber(value.load_balancing_config.dns_failover.minimum_healthy_targets_percentage) > 100
                )
              : 
                true
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Target Groups, su propiedad load_balancing_config.dns_failover.minimum_healthy_targets_percentage no tiene un valor correcto. Debe valer o bien off o bien un número entre 0 y 100."
    }
  }
}

##################################################
# TARGET GROUP - LOAD BALANCER CONFIG - STICKINESS
##################################################

resource "null_resource" "pre_check_target_group_lb_config_stickiness_type_has_value_when_enabled" {
  depends_on = [ 
    null_resource.pre_check_target_group_lb_config_dns_failover_healthy_targets_percentage_value
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in var.target_group_config : 
          false 
          if (
            (
              value.load_balancing_config.stickiness.type == null
            ) && (
              value.load_balancing_config.stickiness.enabled
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Target Groups, su propiedad load_balancing_config.stickiness.type no tiene valor cuando el stickiness está habilitado, es decir, load_balancing_config.stickiness.enabled = true. Esto no está permitido, si se habilita el stickiness, load_balancing_config.stickiness.type debe tener valor."
    }
  }
}

resource "null_resource" "pre_check_target_group_lb_config_stickiness_type_value" {
  depends_on = [ 
    null_resource.pre_check_target_group_lb_config_stickiness_type_has_value_when_enabled
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in var.target_group_config : 
          false 
          if (
            (
              value.load_balancing_config.stickiness.type != null
            ) && (
              ! contains(
                local.target_group_lb_config_stickiness_type_allowed_values,
                value.load_balancing_config.stickiness.type
              )
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Target Groups, en su propiedad load_balancing_config.stickiness.type , se ha indicado un valor no permitido. Los valores permitidos son: ${join(",",local.target_group_lb_config_stickiness_type_allowed_values)} ."
    }
  }
}

resource "null_resource" "pre_check_target_group_linked_to_nlb_lb_config_stickiness_type_value" {
  depends_on = [ 
    null_resource.pre_check_target_group_lb_config_stickiness_type_value
  ]
  
  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in local.__target_groups_objects_linked_to_nlb_map : 
          false 
          if (
            (
              value.load_balancing_config.stickiness.type != null
            ) && (
              ! contains(
                local.nlb_target_group_lb_config_stickiness_type_allowed_values,
                value.load_balancing_config.stickiness.type
              )
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Target Groups enlazados a NLBs, en su propiedad load_balancing_config.stickiness.type , se ha indicado un valor no permitido. Los valores permitidos para TGs vinculados a NLBs son: ${join(",",local.nlb_target_group_lb_config_stickiness_type_allowed_values)} ."
    }
  }
}

resource "null_resource" "pre_check_target_group_linked_to_alb_lb_config_stickiness_type_value" {
  depends_on = [ 
    null_resource.pre_check_target_group_linked_to_nlb_lb_config_stickiness_type_value
  ]
  
  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in local.__target_groups_objects_linked_to_alb_map : 
          false 
          if (
            (
              value.load_balancing_config.stickiness.type != null
            ) && (
              ! contains(
                local.alb_target_group_lb_config_stickiness_type_allowed_values,
                value.load_balancing_config.stickiness.type
              )
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Target Groups enlazados a ALBs, en su propiedad load_balancing_config.stickiness.type , se ha indicado un valor no permitido. Los valores permitidos para TGs vinculados a ALBs son: ${join(",",local.alb_target_group_lb_config_stickiness_type_allowed_values)} ."
    }
  }
}

resource "null_resource" "pre_check_target_group_lb_config_stickiness_cookie_name_has_value_only_when_type_app_cookie" {
  depends_on = [ 
    null_resource.pre_check_target_group_linked_to_alb_lb_config_stickiness_type_value
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in var.target_group_config : 
          false 
          if (
            (
              (
                value.load_balancing_config.stickiness.cookie_name != null
              ) && (
                value.load_balancing_config.stickiness.type == null
              )
            ) || (
              (
                value.load_balancing_config.stickiness.cookie_name != null
              ) && (
                value.load_balancing_config.stickiness.type != null
              ) && (
                value.load_balancing_config.stickiness.type != "app_cookie"
              )
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Target Groups, su propiedad load_balancing_config.stickiness.cookie_name solo debe tener valor en caso de que load_balancing_config.stickiness.type valga app_cookie ."
    }
  }
}

resource "null_resource" "pre_check_target_group_lb_config_stickiness_cookie_name_required_when_type_app_cookie" {
  depends_on = [ 
    null_resource.pre_check_target_group_lb_config_stickiness_cookie_name_has_value_only_when_type_app_cookie
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in var.target_group_config : 
          false 
          if (
            (
              value.load_balancing_config.stickiness.type == "app_cookie"
            ) && (
              value.load_balancing_config.stickiness.cookie_name == null
            ) 
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Target Groups, se le ha dado a la propiedad load_balancing_config.stickiness.type el valor app_cookie , pero load_balancing_config.stickiness.cookie_name no tiene valor. Cuando se quiere usar stickiness de tipo app_cookie , es necesario indicar un valor para load_balancing_config.stickiness.cookie_name ."
    }
  }
}

resource "null_resource" "pre_check_target_group_lb_config_stickiness_cookie_name_regex" {
  depends_on = [ 
    null_resource.pre_check_target_group_lb_config_stickiness_cookie_name_required_when_type_app_cookie
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in var.target_group_config : 
          false 
          if (
            (
              value.load_balancing_config.stickiness.cookie_name != null
            ) && (
              can(regex(
                local.alb_target_group_lb_config_stickiness_cookie_name_regex,
                value.load_balancing_config.stickiness.cookie_name 
              ))
            ) 
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Target Groups, se le ha dado a la propiedad load_balancing_config.stickiness.cookie_name un valor incorrecto. El nombre de la cookie facilitado NO debe cumplir con la siguiente expresion regular: ${local.alb_target_group_lb_config_stickiness_cookie_name_regex} ."
    }
  }
}

resource "null_resource" "pre_check_target_group_lb_config_stickiness_cookie_duration_has_value_only_when_type_lb_cookie" {
  depends_on = [ 
    null_resource.pre_check_target_group_lb_config_stickiness_cookie_name_regex
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in var.target_group_config : 
          false 
          if (
            (
              (
                value.load_balancing_config.stickiness.cookie_duration != null
              ) && (
                value.load_balancing_config.stickiness.type == null
              )
            ) || (
              (
                value.load_balancing_config.stickiness.cookie_duration != null
              ) && (
                value.load_balancing_config.stickiness.type != null
              ) && (
                value.load_balancing_config.stickiness.type != "lb_cookie"
              )
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Target Groups, su propiedad load_balancing_config.stickiness.cookie_duration solo debe tener valor en caso de que load_balancing_config.stickiness.type valga lb_cookie ."
    }
  }
}

resource "null_resource" "pre_check_target_group_lb_config_stickiness_cookie_duration_value" {
  depends_on = [ 
    null_resource.pre_check_target_group_lb_config_stickiness_cookie_duration_has_value_only_when_type_lb_cookie
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in var.target_group_config : 
          false 
          if (
            (
              value.load_balancing_config.stickiness.cookie_duration != null
            ) && (
              (
                value.load_balancing_config.stickiness.cookie_duration < 1
              ) || (
                value.load_balancing_config.stickiness.cookie_duration > 604800
              )
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Target Groups, su propiedad load_balancing_config.stickiness.cookie_duration tiene un valor incorrecto. Debe ser un número entre 1 y 604800."
    }
  }
}