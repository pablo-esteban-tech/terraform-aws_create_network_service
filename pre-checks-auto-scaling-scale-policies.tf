##################################################
# AUTO SCALING - SCALING - POLICIES
##################################################

resource "null_resource" "pre_check_auto_scaling_policies_conflict_with_desired_units" {
  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in var.auto_scaling_config :
          false
          if (
            (
              value.capacity.desired_units != null
            ) && (
              (
                value.policies.auto_scaling_policies != null
              ) && (
                length(keys(value.policies.auto_scaling_policies)) > 0
              )
            )
          )
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups, la propiedad capacity.desired_units , con que se decide utilizar escalado manual, no debe tener valor mientras se ha declarado al menos una política de autoescalado en policies.auto_scaling_policies ."
    }
  }
}

resource "null_resource" "pre_check_auto_scaling_policies_scaling_type" {
  depends_on = [
    null_resource.pre_check_auto_scaling_policies_conflict_with_desired_units
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in var.auto_scaling_config :
          [
            for key_pol, value_pol in value.policies.auto_scaling_policies :
            false 
            if (
              length([
                for i in local.auto_scaling_policies_types :
                i 
                if (
                  value_pol[i] != null
                )
              ]) != 1
            )
          ]
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups, no se ha configurado correctamente alguna política de autoescalado, ya que o bien se ha dado valor a más de uno de los objetos ${join(",",local.auto_scaling_policies_types)} , o bien no se ha dado valor a ninguno. Solamente puede darse valor a uno de ellos."
    }
  }
}

resource "null_resource" "pre_check_auto_scaling_policies_instance_warmup_incompatible_with_simple_scaling" {
  depends_on = [
    null_resource.pre_check_auto_scaling_policies_scaling_type
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in var.auto_scaling_config :
          [
            for key_pol, value_pol in value.policies.auto_scaling_policies :
            false 
            if (
              (
                value_pol.simple_scaling != null
              ) && (
                value_pol.instance_warmup != null
              )
            )
          ]
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups donde se han indicado políticas de autoescalado de tipo simple_scaling, se ha dado valor a la propiedad instance_warmup . Esta propiedad es incompatible con políticas de tipo simple_scaling ."
    }
  }
}

resource "null_resource" "pre_check_auto_scaling_policies_simple_step_cloudwatch_alarms_names_unique" {
  depends_on = [
    null_resource.pre_check_auto_scaling_policies_instance_warmup_incompatible_with_simple_scaling
  ]

  lifecycle {
    precondition {
      condition = length(flatten(concat(
        [
          for key, value in var.auto_scaling_config :
          [
            for key_pol, value_pol in value.policies.auto_scaling_policies :
            value_pol.simple_scaling.cloudwatch_alarm.name
            if (
              (
                value_pol.simple_scaling != null
              ) && (
                value_pol.simple_scaling.cloudwatch_alarm.name != null
              )
            )
          ]
        ],
        [
          for key, value in var.auto_scaling_config :
          [
            for key_pol, value_pol in value.policies.auto_scaling_policies :
            value_pol.step_scaling.cloudwatch_alarm.name
            if (
              (
                value_pol.step_scaling != null
              ) && (
                value_pol.step_scaling.cloudwatch_alarm.name != null
              )
            )
          ]
        ]
      ))) == length(toset(flatten(concat(
        [
          for key, value in var.auto_scaling_config :
          [
            for key_pol, value_pol in value.policies.auto_scaling_policies :
            value_pol.simple_scaling.cloudwatch_alarm.name
            if (
              (
                value_pol.simple_scaling != null
              ) && (
                value_pol.simple_scaling.cloudwatch_alarm.name != null
              )
            )
          ]
        ],
        [
          for key, value in var.auto_scaling_config :
          [
            for key_pol, value_pol in value.policies.auto_scaling_policies :
            value_pol.step_scaling.cloudwatch_alarm.name
            if (
              (
                value_pol.step_scaling != null
              ) && (
                value_pol.step_scaling.cloudwatch_alarm.name != null
              )
            )
          ]
        ]
      ))))

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups, no se ha configurado correctamente alguna política de autoescalado, ya que se han dado varios nombres iguales a alertas de Cloudwatch, en el caso de políticas de tipo simple_scaling y step_scaling. Estos nombres, en caso de darlos, deben ser únicos en todo el módulo."
    }
  }
}

##################################################
# AUTO SCALING - SCALING - POLICIES - SIMPLE SCALING
##################################################

resource "null_resource" "pre_check_auto_scaling_policies_simple_scaling_type_value" {
  depends_on = [
    null_resource.pre_check_auto_scaling_policies_simple_step_cloudwatch_alarms_names_unique
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in var.auto_scaling_config :
          [
            for key_pol, value_pol in value.policies.auto_scaling_policies :
            false 
            if (
              (
                value_pol.simple_scaling != null
              ) && (
                ! contains(
                  local.auto_scaling_policies_simple_scaling_type_allowed_values,
                  value_pol.simple_scaling.adjustment.type
                )
              )
            )
          ]
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups donde se han indicado políticas de autoescalado de tipo simple_scaling, se ha dado un valor incorrecto a la propiedad simple_scaling.adjustment.type . Los valores permitidos son: ${join(",",local.auto_scaling_policies_simple_scaling_type_allowed_values)} ."
    }
  }
}

resource "null_resource" "pre_check_auto_scaling_policies_simple_scaling_value_when_changeincapacity_type" {
  depends_on = [
    null_resource.pre_check_auto_scaling_policies_simple_scaling_type_value
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in local.__auto_scaling_policies_simple_scaling_map :
          false 
          if (
            (
              value.simple_scaling.adjustment.type == "ChangeInCapacity"
            ) && (
              abs(value.simple_scaling.adjustment.value) > (
                var.auto_scaling_config[
                  value.auto_scaling_group_name
                ].capacity.max_size 
                - 
                var.auto_scaling_config[
                  value.auto_scaling_group_name
                ].capacity.min_size 
              )
            )
          )
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups donde se han indicado políticas de autoescalado de tipo simple_scaling, se ha dado un valor incorrecto a la propiedad simple_scaling.adjustment.value , cuya acción sobre la capacidad efectiva no debe ser mayor que capacity.max_size , en caso de que el tipo de valor sea ChangeInCapacity ."
    }
  }
}

resource "null_resource" "pre_check_auto_scaling_policies_simple_scaling_value_when_exactcapacity_type" {
  depends_on = [
    null_resource.pre_check_auto_scaling_policies_simple_scaling_value_when_exactcapacity_type
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in local.__auto_scaling_policies_simple_scaling_map :
          false 
          if (
            (
              value.simple_scaling.adjustment.type == "ExactCapacity"
            ) && (
              (
                value.simple_scaling.adjustment.value 
                > 
                var.auto_scaling_config[
                  value.auto_scaling_group_name
                ].capacity.max_size 
              ) || (
                value.simple_scaling.adjustment.value 
                <
                var.auto_scaling_config[
                  value.auto_scaling_group_name
                ].capacity.min_size 
              )
            )
          )
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups donde se han indicado políticas de autoescalado de tipo simple_scaling, se ha dado un valor incorrecto a la propiedad simple_scaling.adjustment.value , que debe quedar en el rango establecido por capacity.max_size y capacity.min_size , en caso de que el tipo de valor sea ExactCapacity ."
    }
  }
}

resource "null_resource" "pre_check_auto_scaling_policies_simple_scaling_value_when_percentchangeincapacity_type" {
  depends_on = [
    null_resource.pre_check_auto_scaling_policies_simple_scaling_value_when_exactcapacity_type
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in local.__auto_scaling_policies_simple_scaling_map :
          false 
          if (
            (
              value.simple_scaling.adjustment.type == "PercentChangeInCapacity"
            ) && (
              (
                value.simple_scaling.adjustment.value > 100
              ) || (
                value.simple_scaling.adjustment.value < -100
              )
            )
          )
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups donde se han indicado políticas de autoescalado de tipo simple_scaling, se ha dado un valor incorrecto a la propiedad simple_scaling.adjustment.value , que debe estar entre -100 y 100 , en caso de que el tipo de valor sea PercentChangeInCapacity ."
    }
  }
}

resource "null_resource" "pre_check_auto_scaling_policies_simple_scaling_min_magnitude_only_when_percentchangeincapacity_type" {
  depends_on = [
    null_resource.pre_check_auto_scaling_policies_simple_scaling_value_when_percentchangeincapacity_type
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in local.__auto_scaling_policies_simple_scaling_map :
          false 
          if (
            (
              value.simple_scaling.adjustment.min_magnitude != null
            ) && (
              value.simple_scaling.adjustment.type != "PercentChangeInCapacity"
            )
          )
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups donde se han indicado políticas de autoescalado de tipo simple_scaling, se ha dado valor indebido a la propiedad simple_scaling.adjustment.min_magnitude . Esta propiedad solo puede tener valor cuando simple_scaling.adjustment.type vale PercentChangeInCapacity ."
    }
  }
}

##################################################
# AUTO SCALING - SCALING - POLICIES - SIMPLE SCALING - ALARM
################################################## 

resource "null_resource" "pre_check_auto_scaling_policies_simple_scaling_alarm_operator_value" {
  depends_on = [
    null_resource.pre_check_auto_scaling_policies_simple_scaling_min_magnitude_only_when_percentchangeincapacity_type
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in local.__auto_scaling_policies_simple_scaling_map :
          false 
          if (
            (
              value.simple_scaling.cloudwatch_alarm.comparison_operator != null
            ) && (
              ! contains(
                local.auto_scaling_policies_simple_step_scaling_alarm_operator_allowed_values,
                value.simple_scaling.cloudwatch_alarm.comparison_operator
              )
            )
          )
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups donde se han indicado políticas de autoescalado de tipo simple_scaling, se ha dado valor indebido a la propiedad simple_scaling.cloudwatch_alarm.comparison_operator . Esta propiedad tiene los siguientes valores permitidos: ${join(",", local.auto_scaling_policies_simple_step_scaling_alarm_operator_allowed_values)} ."
    }
  }
}

resource "null_resource" "pre_check_auto_scaling_policies_simple_scaling_alarm_custom_metrics_amount" {
  depends_on = [
    null_resource.pre_check_auto_scaling_policies_simple_scaling_alarm_operator_value
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in local.__auto_scaling_policies_simple_scaling_map :
          false 
          if (
            (
              value.simple_scaling.cloudwatch_alarm.custom_metrics != null
            ) && (
              (
                length(value.simple_scaling.cloudwatch_alarm.custom_metrics) < 1
              ) || (
                length(value.simple_scaling.cloudwatch_alarm.custom_metrics) > 20
              )
            )
          )
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups donde se han indicado políticas de autoescalado de tipo simple_scaling, se ha dado una cantidad de métricas inapropiada para la propiedad simple_scaling.cloudwatch_alarm.custom_metrics . La cantidad de métricas debe estar entre 1 y 20."
    }
  }
}

resource "null_resource" "pre_check_auto_scaling_policies_simple_scaling_alarm_custom_metrics_id_unique" {
  depends_on = [
    null_resource.pre_check_auto_scaling_policies_simple_scaling_alarm_custom_metrics_amount
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in local.__auto_scaling_policies_simple_scaling_map :
          false 
          if (
            length([
              for i in value.simple_scaling.cloudwatch_alarm.custom_metrics :
              i.id 
            ]) != length(toset([
              for i in value.simple_scaling.cloudwatch_alarm.custom_metrics :
              i.id 
            ]))
          )
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups donde se han indicado políticas de autoescalado de tipo simple_scaling, se ha proporcionado una configuración incorrecta en custom_metrics: la propiedad simple_scaling.cloudwatch_alarm.custom_metrics[*].id no puede repetirse entre ninguno de los objetos declarados en el list simple_scaling.cloudwatch_alarm.custom_metrics ."
    }
  }
}

resource "null_resource" "pre_check_auto_scaling_policies_simple_scaling_alarm_custom_metrics_only_one_returns_data" {
  depends_on = [
    null_resource.pre_check_auto_scaling_policies_simple_scaling_alarm_custom_metrics_id_unique
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in local.__auto_scaling_policies_simple_scaling_map :
          false 
          if (
            length([
              for i in value.simple_scaling.cloudwatch_alarm.custom_metrics : 
              i 
              if (
                i.return_data == true
              )
            ]) != 1
          )            
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups donde se han indicado políticas de autoescalado de tipo simple_scaling, y se ha utilizado simple_scaling.cloudwatch_alarm.custom_metrics . Sin embargo, o bien más de un objeto o bien ninguno de los declarado en dicho list tiene su propiedad return_data = true . Uno y solo uno de dichos objetos en un mismo array debe retornar datos."
    }
  }
}

resource "null_resource" "pre_check_auto_scaling_policies_simple_scaling_alarm_custom_metrics_expression_conflicts_with_metric_stat" {
  depends_on = [
    null_resource.pre_check_auto_scaling_policies_simple_scaling_alarm_custom_metrics_only_one_returns_data
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in local.__auto_scaling_policies_simple_scaling_map : 
          [
            for i in value.simple_scaling.cloudwatch_alarm.custom_metrics :
            false
            if (
              (
                (
                  i.metric_stat != null
                ) && (
                  i.expression != null
                )
              ) || (
                (
                  i.metric_stat == null
                ) && (
                  i.expression == null
                )
              )
            )
          ]
          if (
            value.simple_scaling.cloudwatch_alarm.custom_metrics != null
          )
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups donde se han indicado políticas de autoescalado de tipo simple_scaling, se ha proporcionado una configuración incorrecta en custom_metrics: la propiedad simple_scaling.cloudwatch_alarm.custom_metrics[*].expression no debe tener valor al mismo tiempo que el objeto simple_scaling.cloudwatch_alarm.custom_metrics[*].metric_stat , pero es necesario indicar uno de ellos."
    }
  }
}

resource "null_resource" "pre_check_auto_scaling_policies_simple_scaling_alarm_custom_metrics_metric_stat_value" {
  depends_on = [
    null_resource.pre_check_auto_scaling_policies_simple_scaling_alarm_custom_metrics_expression_conflicts_with_metric_stat
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in local.__auto_scaling_policies_simple_scaling_map : 
          [
            for i in value.simple_scaling.cloudwatch_alarm.custom_metrics :
            false
            if (
              (
                i.metric_stat != null 
              ) && (
                ! contains(
                  local.auto_scaling_policies_custom_metrics_stat_allowed_values,
                  i.metric_stat.stat
                )
              )
            )
          ]
          if (
            value.simple_scaling.cloudwatch_alarm.custom_metrics != null
          )
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups donde se han indicado políticas de autoescalado de tipo simple_scaling, se ha proporcionado un valor inapropiado en la propiedad simple_scaling.cloudwatch_alarm.custom_metrics[*].metric_stat.stat . Los valores permitidos son: ${join(",", local.auto_scaling_policies_custom_metrics_stat_allowed_values)} ."
    }
  }
}

##################################################
# AUTO SCALING - SCALING - POLICIES - STEP SCALING
##################################################

resource "null_resource" "pre_check_auto_scaling_policies_step_scaling_at_least_one_step_declared" {
  depends_on = [
    null_resource.pre_check_auto_scaling_policies_simple_scaling_alarm_custom_metrics_metric_stat_value
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in local.__auto_scaling_policies_step_scaling_map :
          false 
          if (
            length(value.step_scaling.adjustment.steps) == 0
          )
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups donde se han indicado políticas de autoescalado de tipo step_scaling, se debe indicar al menos un objeto en el listado step_scaling.adjustment.steps ."
    }
  }
}

resource "null_resource" "pre_check_auto_scaling_policies_step_scaling_at_least_one_bound_declared" {
  depends_on = [
    null_resource.pre_check_auto_scaling_policies_step_scaling_at_least_one_step_declared
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in local.__auto_scaling_policies_step_scaling_map :
          [
            for i in value.step_scaling.adjustment.steps :
            false 
            if (
              (
                i.lower_bound == null
              ) && (
                i.upper_bound == null
              )
            )
          ]
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups donde se han indicado políticas de autoescalado de tipo step_scaling, en cada uno de los steps, es necesario especificar al menos uno de lower_bound o upper_bound . Ambos no deben valer null."
    }
  }
}

resource "null_resource" "pre_check_auto_scaling_policies_step_scaling_steps_upper_bound_unique" {
  depends_on = [
    null_resource.pre_check_auto_scaling_policies_step_scaling_at_least_one_bound_declared
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in local.__auto_scaling_policies_step_scaling_map :
          false 
          if (
            length([
              for i in value.step_scaling.adjustment.steps :
              i.upper_bound 
              if (
                i.upper_bound != null
              )
            ]) != length(toset([
              for i in value.step_scaling.adjustment.steps :
              i.upper_bound 
              if (
                i.upper_bound != null
              )
            ]))
          )            
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups donde se han indicado políticas de autoescalado de tipo step_scaling, se ha indicado el mismo valor para la propiedad upper_bound en varios steps . Esto no está permitido, cada step dentro de una misma política debe tener un valor único."
    }
  }
}

resource "null_resource" "pre_check_auto_scaling_policies_step_scaling_steps_lower_bound_unique" {
  depends_on = [
    null_resource.pre_check_auto_scaling_policies_step_scaling_steps_upper_bound_unique
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in local.__auto_scaling_policies_step_scaling_map :
          false 
          if (
            length([
              for i in value.step_scaling.adjustment.steps :
              i.lower_bound 
              if (
                i.lower_bound != null
              )
            ]) != length(toset([
              for i in value.step_scaling.adjustment.steps :
              i.lower_bound 
              if (
                i.lower_bound != null
              )
            ]))
          )           
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups donde se han indicado políticas de autoescalado de tipo step_scaling, se ha indicado el mismo valor para la propiedad lower_bound en varios steps . Esto no está permitido, cada step dentro de una misma política debe tener un valor único."
    }
  }
}

resource "null_resource" "pre_check_auto_scaling_policies_step_scaling_steps_range_fully_covered" {
  depends_on = [
    null_resource.pre_check_auto_scaling_policies_step_scaling_steps_lower_bound_unique
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in local.auto_scaling_policies_step_scaling_steps_sorted_per_policy : 
          [
            for i in range(length(value)) :
            false
            if (
              (
                (
                  can(value[i - 1]) 
                ) && (
                  (
                    value[i - 1].upper_bound == null
                  ) || (
                    value[i - 1].upper_bound != value[i].lower_bound
                  )
                )
              ) || (
                (
                  can(value[i + 1]) 
                ) && (
                  (
                    value[i + 1].lower_bound == null
                  ) || (
                    value[i + 1].lower_bound != value[i].upper_bound
                  )
                )
              )
            )
          ]
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups donde se han indicado políticas de autoescalado de tipo step_scaling, se ha proporcionado una configuración incorrecta para los steps. Todo el rango indicado desde el step con lower_bound de menor valor ó null, hasta el step con upper_bound de mayor valor ó null, debe ser cubierto completamente con steps. Además, en caso de políticas con más de un step, el valor de upper_bound de un step debe ser igual que el valor de lower_bound del siguiente (a menos que sea null), y el valor lower_bound debe ser igual al de upper_bound del anterior (a menos que sea null)."
    }
  }
}

resource "null_resource" "pre_check_auto_scaling_policies_step_scaling_only_one_step_with_only_lower_bound" {
  depends_on = [
    null_resource.pre_check_auto_scaling_policies_step_scaling_steps_range_fully_covered
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in local.__auto_scaling_policies_step_scaling_map :
          false 
          if (
            length([
              for i in value.step_scaling.adjustment.steps :
              true 
              if (
                (
                  i.lower_bound != null
                ) && (
                  i.upper_bound == null
                )
              )
            ]) > 1
          )
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups donde se han indicado políticas de autoescalado de tipo step_scaling, en el list steps, debe declararse como máximo un step de cada list con su propiedad lower_bound con valor, y upper_bound sin valor."
    }
  }
}

resource "null_resource" "pre_check_auto_scaling_policies_step_scaling_only_one_step_with_only_upper_bound" {
  depends_on = [
    null_resource.pre_check_auto_scaling_policies_step_scaling_only_one_step_with_only_lower_bound
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in local.__auto_scaling_policies_step_scaling_map :
          false 
          if (
            length([
              for i in value.step_scaling.adjustment.steps :
              true 
              if (
                (
                  i.upper_bound != null
                ) && (
                  i.lower_bound == null
                )
              )
            ]) > 1
          )
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups donde se han indicado políticas de autoescalado de tipo step_scaling, en el list steps, debe declararse como máximo un step de cada list con su propiedad upper_bound con valor, y lower_bound sin valor."
    }
  }
}

resource "null_resource" "pre_check_auto_scaling_policies_step_scaling_must_one_step_with_only_upper_bound_if_negative_bounds" {
  depends_on = [
    null_resource.pre_check_auto_scaling_policies_step_scaling_only_one_step_with_only_upper_bound
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in local.__auto_scaling_policies_step_scaling_map :
          false 
          if (
            (
              contains(
                [
                  for i in value.step_scaling.adjustment.steps :
                  true 
                  if (
                    (
                      (
                        i.lower_bound != null
                      ) && (
                        i.lower_bound < 0
                      )
                    ) || (
                      (
                        i.upper_bound != null
                      ) && (
                        i.upper_bound < 0
                      )
                    )
                  )
                ],
                true
              )
            ) && (
              length([
                for i in value.step_scaling.adjustment.steps :
                true 
                if (
                  (
                    i.lower_bound == null
                  ) && (
                    i.upper_bound != null
                  )
                )
              ]) != 1
            )
          )
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups donde se han indicado políticas de autoescalado de tipo step_scaling, en el list steps, en caso de que al menos uno de los valores proporcionados a lower_bound ó upper_bound sea negativo, en dicho list debe declararse un step con su propiedad lower_bound sin valor, y upper_bound con valor."
    }
  }
}

resource "null_resource" "pre_check_auto_scaling_policies_step_scaling_must_one_step_with_only_lower_bound_if_positive_bounds" {
  depends_on = [
    null_resource.pre_check_auto_scaling_policies_step_scaling_must_one_step_with_only_upper_bound_if_negative_bounds
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in local.__auto_scaling_policies_step_scaling_map :
          false 
          if (
            (
              contains(
                [
                  for i in value.step_scaling.adjustment.steps :
                  true 
                  if (
                    (
                      (
                        i.lower_bound != null
                      ) && (
                        i.lower_bound > 0
                      )
                    ) || (
                      (
                        i.upper_bound != null
                      ) && (
                        i.upper_bound > 0
                      )
                    )
                  )
                ],
                true
              )
            ) && (
              length([
                for i in value.step_scaling.adjustment.steps :
                true 
                if (
                  (
                    i.upper_bound == null
                  ) && (
                    i.lower_bound != null
                  )
                )
              ]) != 1
            )
          )
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups donde se han indicado políticas de autoescalado de tipo step_scaling, en el list steps, en caso de que al menos uno de los valores proporcionados a lower_bound ó upper_bound sea positivo, en dicho list debe declararse un step con su propiedad lower_bound con valor, y upper_bound sin valor."
    }
  }
}

resource "null_resource" "pre_check_auto_scaling_policies_step_scaling_type_value" {
  depends_on = [
    null_resource.pre_check_auto_scaling_policies_step_scaling_must_one_step_with_only_lower_bound_if_positive_bounds
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in var.auto_scaling_config :
          [
            for key_pol, value_pol in value.policies.auto_scaling_policies :
            false 
            if (
              (
                value_pol.step_scaling != null
              ) && (
                ! contains(
                  local.auto_scaling_policies_step_scaling_type_allowed_values,
                  value_pol.step_scaling.adjustment.type
                )
              )
            )
          ]
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups donde se han indicado políticas de autoescalado de tipo step_scaling, se ha dado un valor incorrecto a la propiedad step_scaling.adjustment.type . Los valores permitidos son: ${join(",",local.auto_scaling_policies_step_scaling_type_allowed_values)} ."
    }
  }
}

resource "null_resource" "pre_check_auto_scaling_policies_step_scaling_value_when_changeincapacity_type" {
  depends_on = [
    null_resource.pre_check_auto_scaling_policies_step_scaling_type_value
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in local.__auto_scaling_policies_step_scaling_map :
          [
            for i in value.step_scaling.adjustment.steps :
            false
            if (
              abs(i.value) > (
                var.auto_scaling_config[
                  value.auto_scaling_group_name
                ].capacity.max_size 
                - 
                var.auto_scaling_config[
                  value.auto_scaling_group_name
                ].capacity.min_size 
              )
            )
          ]
          if (
            value.step_scaling.adjustment.type == "ChangeInCapacity"
          )
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups donde se han indicado políticas de autoescalado de tipo step_scaling, se ha dado un valor incorrecto a la propiedad step_scaling.adjustment.steps[*].value , cuya acción sobre la capacidad efectiva no debe ser mayor que capacity.max_size , en caso de que el tipo de valor sea ChangeInCapacity ."
    }
  }
}

resource "null_resource" "pre_check_auto_scaling_policies_step_scaling_value_when_exactcapacity_type" {
  depends_on = [
    null_resource.pre_check_auto_scaling_policies_step_scaling_value_when_changeincapacity_type
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in local.__auto_scaling_policies_step_scaling_map :
          [
            for i in value.step_scaling.adjustment.steps :
            false
            if (
              (
                i.value 
                > 
                var.auto_scaling_config[
                  value.auto_scaling_group_name
                ].capacity.max_size 
              ) || (
                i.value 
                <
                var.auto_scaling_config[
                  value.auto_scaling_group_name
                ].capacity.min_size 
              )
            )
          ]
          if (
            value.step_scaling.adjustment.type == "ExactCapacity"
          )
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups donde se han indicado políticas de autoescalado de tipo step_scaling, se ha dado un valor incorrecto a la propiedad step_scaling.adjustment.steps[*].value , que debe quedar en el rango establecido por capacity.max_size y capacity.min_size , en caso de que el tipo de valor sea ExactCapacity ."
    }
  }
}

resource "null_resource" "pre_check_auto_scaling_policies_step_scaling_value_when_percentchangeincapacity_type" {
  depends_on = [
    null_resource.pre_check_auto_scaling_policies_step_scaling_value_when_exactcapacity_type
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in local.__auto_scaling_policies_step_scaling_map :
          [
            for i in value.step_scaling.adjustment.steps :
            false
            if (
              (
                i.value > 100
              ) || (
                i.value < -100 
              )
            )
          ]
          if (
            value.step_scaling.adjustment.type == "PercentChangeInCapacity"
          )
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups donde se han indicado políticas de autoescalado de tipo step_scaling, se ha dado un valor incorrecto a la propiedad step_scaling.adjustment.steps[*].value , que debe estar entre -100 y 100 , en caso de que el tipo de valor sea PercentChangeInCapacity ."
    }
  }
}

resource "null_resource" "pre_check_auto_scaling_policies_step_scaling_min_magnitude_only_when_percentchangeincapacity_type" {
  depends_on = [
    null_resource.pre_check_auto_scaling_policies_step_scaling_value_when_percentchangeincapacity_type
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in local.__auto_scaling_policies_step_scaling_map :
          false 
          if (
            (
              value.step_scaling.adjustment.min_magnitude != null
            ) && (
              value.step_scaling.adjustment.type != "PercentChangeInCapacity"
            )
          )
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups donde se han indicado políticas de autoescalado de tipo step_scaling, se ha dado valor indebido a la propiedad step_scaling.adjustment.min_magnitude . Esta propiedad solo puede tener valor cuando step_scaling.adjustment.type vale PercentChangeInCapacity ."
    }
  }
}

resource "null_resource" "pre_check_auto_scaling_policies_step_scaling_upper_bound_greater_than_lower_bound" {
  depends_on = [
    null_resource.pre_check_auto_scaling_policies_step_scaling_min_magnitude_only_when_percentchangeincapacity_type
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in local.__auto_scaling_policies_step_scaling_map :
          [
            for i in value.step_scaling.adjustment.steps :
            false
            if (
              (
                i.lower_bound != null
              ) && (
                i.upper_bound != null
              ) && (
                i.upper_bound < i.lower_bound 
              )
            )
          ]
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups donde se han indicado políticas de autoescalado de tipo step_scaling, se ha dado valores indebidos a las propiedades step_scaling.adjustment.steps[*].lower_bound y step_scaling.adjustment.steps[*].upper_bound . En caso de dar valor a ambos parámbas propiedades, la primera debe ser menor que la segunda."
    }
  }
}

##################################################
# AUTO SCALING - SCALING - POLICIES - STEP SCALING - ALARM
##################################################

resource "null_resource" "pre_check_auto_scaling_policies_step_scaling_alarm_operator_value" {
  depends_on = [
    null_resource.pre_check_auto_scaling_policies_step_scaling_upper_bound_greater_than_lower_bound
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in local.__auto_scaling_policies_step_scaling_map :
          false 
          if (
            (
              value.step_scaling.cloudwatch_alarm.comparison_operator != null
            ) && (
              ! contains(
                local.auto_scaling_policies_simple_step_scaling_alarm_operator_allowed_values,
                value.step_scaling.cloudwatch_alarm.comparison_operator
              )
            )
          )
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups donde se han indicado políticas de autoescalado de tipo step_scaling, se ha dado valor indebido a la propiedad step_scaling.cloudwatch_alarm.comparison_operator . Esta propiedad tiene los siguientes valores permitidos: ${join(",", local.auto_scaling_policies_simple_step_scaling_alarm_operator_allowed_values)} ."
    }
  }
}

resource "null_resource" "pre_check_auto_scaling_policies_step_scaling_alarm_custom_metrics_amount" {
  depends_on = [
    null_resource.pre_check_auto_scaling_policies_step_scaling_alarm_operator_value
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in local.__auto_scaling_policies_step_scaling_map :
          false 
          if (
            (
              value.step_scaling.cloudwatch_alarm.custom_metrics != null
            ) && (
              (
                length(value.step_scaling.cloudwatch_alarm.custom_metrics) < 1
              ) || (
                length(value.step_scaling.cloudwatch_alarm.custom_metrics) > 20
              )
            )
          )
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups donde se han indicado políticas de autoescalado de tipo step_scaling, se ha dado una cantidad de métricas inapropiada para la propiedad step_scaling.cloudwatch_alarm.custom_metrics . La cantidad de métricas debe estar entre 1 y 20."
    }
  }
}

resource "null_resource" "pre_check_auto_scaling_policies_step_scaling_alarm_custom_metrics_id_unique" {
  depends_on = [
    null_resource.pre_check_auto_scaling_policies_step_scaling_alarm_custom_metrics_amount
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in local.__auto_scaling_policies_step_scaling_map :
          false 
          if (
            length([
              for i in value.step_scaling.cloudwatch_alarm.custom_metrics :
              i.id 
            ]) != length(toset([
              for i in value.step_scaling.cloudwatch_alarm.custom_metrics :
              i.id 
            ]))
          )
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups donde se han indicado políticas de autoescalado de tipo step_scaling, se ha proporcionado una configuración incorrecta en custom_metrics: la propiedad step_scaling.cloudwatch_alarm.custom_metrics[*].id no puede repetirse entre ninguno de los objetos declarados en el list step_scaling.cloudwatch_alarm.custom_metrics ."
    }
  }
}

resource "null_resource" "pre_check_auto_scaling_policies_step_scaling_alarm_custom_metrics_only_one_returns_data" {
  depends_on = [
    null_resource.pre_check_auto_scaling_policies_step_scaling_alarm_custom_metrics_id_unique
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in local.__auto_scaling_policies_step_scaling_map :
          false 
          if (
            length([
              for i in value.step_scaling.cloudwatch_alarm.custom_metrics : 
              i 
              if (
                i.return_data == true
              )
            ]) != 1
          )            
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups donde se han indicado políticas de autoescalado de tipo step_scaling, y se ha utilizado step_scaling.cloudwatch_alarm.custom_metrics . Sin embargo, o bien más de un objeto o bien ninguno de los declarado en dicho list tiene su propiedad return_data = true . Uno y solo uno de dichos objetos en un mismo array debe retornar datos."
    }
  }
}

resource "null_resource" "pre_check_auto_scaling_policies_step_scaling_alarm_custom_metrics_expression_conflicts_with_metric_stat" {
  depends_on = [
    null_resource.pre_check_auto_scaling_policies_step_scaling_alarm_custom_metrics_only_one_returns_data
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in local.__auto_scaling_policies_step_scaling_map : 
          [
            for i in value.step_scaling.cloudwatch_alarm.custom_metrics :
            false
            if (
              (
                (
                  i.metric_stat != null
                ) && (
                  i.expression != null
                )
              ) || (
                (
                  i.metric_stat == null
                ) && (
                  i.expression == null
                )
              )
            )
          ]
          if (
            value.step_scaling.cloudwatch_alarm.custom_metrics != null
          )
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups donde se han indicado políticas de autoescalado de tipo step_scaling, se ha proporcionado una configuración incorrecta en custom_metrics: la propiedad step_scaling.cloudwatch_alarm.custom_metrics[*].expression no debe tener valor al mismo tiempo que el objeto step_scaling.cloudwatch_alarm.custom_metrics[*].metric_stat , pero es necesario indicar uno de ellos."
    }
  }
}

resource "null_resource" "pre_check_auto_scaling_policies_step_scaling_alarm_custom_metrics_metric_stat_value" {
  depends_on = [
    null_resource.pre_check_auto_scaling_policies_step_scaling_alarm_custom_metrics_expression_conflicts_with_metric_stat
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in local.__auto_scaling_policies_step_scaling_map : 
          [
            for i in value.step_scaling.cloudwatch_alarm.custom_metrics :
            false
            if (
              (
                i.metric_stat != null 
              ) && (
                ! contains(
                  local.auto_scaling_policies_custom_metrics_stat_allowed_values,
                  i.metric_stat.stat
                )
              )
            )
          ]
          if (
            value.step_scaling.cloudwatch_alarm.custom_metrics != null
          )
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups donde se han indicado políticas de autoescalado de tipo step_scaling, se ha proporcionado un valor inapropiado en la propiedad step_scaling.cloudwatch_alarm.custom_metrics[*].metric_stat.stat . Los valores permitidos son: ${join(",", local.auto_scaling_policies_custom_metrics_stat_allowed_values)} ."
    }
  }
}
 
##################################################
# AUTO SCALING - SCALING - POLICIES - TARGET TRACKING SCALING
##################################################

resource "null_resource" "pre_check_auto_scaling_policies_target_tracking_scaling_predefined_or_custom_metric" {
  depends_on = [
    null_resource.pre_check_auto_scaling_policies_scaling_type
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in var.auto_scaling_config :
          [
            for key_pol, value_pol in value.policies.auto_scaling_policies :
            false 
            if (
              (
                value_pol.target_tracking_scaling != null
              ) && (
                value_pol.target_tracking_scaling.predefined_metric != null
              ) && (
                value_pol.target_tracking_scaling.custom_metrics != null
              )
            )
          ]
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups donde se han indicado políticas de autoescalado de tipo target_tracking_scaling, se ha dado valor a los objetos target_tracking_scaling.predefined_metric y target_tracking_scaling.custom_metrics simultáneamente. Solo es posible dar valor a uno de ellos."
    }
  }
}

resource "null_resource" "pre_check_auto_scaling_policies_target_tracking_scaling_predefined_type_value" {
  depends_on = [
    null_resource.pre_check_auto_scaling_policies_target_tracking_scaling_predefined_or_custom_metric
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in var.auto_scaling_config :
          [
            for key_pol, value_pol in value.policies.auto_scaling_policies :
            false 
            if (
              (
                value_pol.target_tracking_scaling != null
              ) && (
                value_pol.target_tracking_scaling.predefined_metric != null
              ) && (
                ! contains(
                  local.auto_scaling_policies_target_tracking_scaling_predefined_type_allowed_values,
                  value_pol.target_tracking_scaling.predefined_metric.type
                )
              )
            )
          ]
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups donde se han indicado políticas de autoescalado de tipo target_tracking_scaling, se ha dado un valor incorrecto a la propiedad target_tracking_scaling.predefined_metric.type , debe ser uno de los siguientes valores: ${join(",", local.auto_scaling_policies_target_tracking_scaling_predefined_type_allowed_values)} ."
    }
  }
}

resource "null_resource" "pre_check_auto_scaling_policies_target_tracking_scaling_predefined_resource_label_only_if_allowed_type" {
  depends_on = [
    null_resource.pre_check_auto_scaling_policies_target_tracking_scaling_predefined_type_value
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in var.auto_scaling_config :
          [
            for key_pol, value_pol in value.policies.auto_scaling_policies :
            false 
            if (
              (
                value_pol.target_tracking_scaling != null
              ) && (
                value_pol.target_tracking_scaling.predefined_metric != null
              ) && (
                value_pol.target_tracking_scaling.predefined_metric.resource_label != null
              ) && (
                ! contains(
                  local.auto_scaling_policies_target_tracking_scaling_predefined_resource_label_required_type,
                  value_pol.target_tracking_scaling.predefined_metric.type
                )
              )
            )
          ]
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups donde se han indicado políticas de autoescalado de tipo target_tracking_scaling, se ha dado valor a la propiedad target_tracking_scaling.predefined_metric.resource_label cuando target_tracking_scaling.predefined_metric.type no tiene un valor adecuado. Para que se pueda dar valor a resource_label , type debe tener uno de los siguientes valores: ${join(",", local.auto_scaling_policies_target_tracking_scaling_predefined_resource_label_required_type)} ."
    }
  }
}

resource "null_resource" "pre_check_auto_scaling_policies_target_tracking_scaling_predefined_resource_label_required_in_type" {
  depends_on = [
    null_resource.pre_check_auto_scaling_policies_target_tracking_scaling_predefined_resource_label_only_if_allowed_type
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in var.auto_scaling_config :
          [
            for key_pol, value_pol in value.policies.auto_scaling_policies :
            false 
            if (
              (
                value_pol.target_tracking_scaling != null
              ) && (
                value_pol.target_tracking_scaling.predefined_metric != null
              ) && (
                value_pol.target_tracking_scaling.predefined_metric.resource_label == null
              ) && (
                contains(
                  local.auto_scaling_policies_target_tracking_scaling_predefined_resource_label_required_type,
                  value_pol.target_tracking_scaling.predefined_metric.type
                )
              )
            )
          ]
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups donde se han indicado políticas de autoescalado de tipo target_tracking_scaling, no se ha dado valor a la propiedad target_tracking_scaling.predefined_metric.resource_label cuando target_tracking_scaling.predefined_metric.type tiene un valor que lo requiere. La propiedad resource_label debe tener valor si type tiene uno de los siguientes valores: ${join(",", local.auto_scaling_policies_target_tracking_scaling_predefined_resource_label_required_type)} ."
    }
  }
}

resource "null_resource" "pre_check_auto_scaling_policies_target_tracking_scaling_predefined_resource_label_tg_name_valid" {
  depends_on = [
    null_resource.pre_check_auto_scaling_policies_target_tracking_scaling_predefined_resource_label_required_in_type
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in var.auto_scaling_config :
          [
            for key_pol, value_pol in value.policies.auto_scaling_policies :
            false 
            if (
              (
                value_pol.target_tracking_scaling != null
              ) && (
                value_pol.target_tracking_scaling.predefined_metric != null
              ) && (
                value_pol.target_tracking_scaling.predefined_metric.resource_label != null
              ) && (
                ! contains(
                  keys(var.target_group_config),
                  value_pol.target_tracking_scaling.predefined_metric.resource_label.target_group_name
                )
              )
            )
          ]
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups donde se han indicado políticas de autoescalado de tipo target_tracking_scaling, se ha dado un valor incorrecto a la propiedad target_tracking_scaling.predefined_metric.resource_label.target_group_name , debe ser el nombre de uno de los Target Groups definidos en var.target_group_config ."
    }
  }
}

resource "null_resource" "pre_check_auto_scaling_policies_target_tracking_scaling_predefined_resource_label_tg_name_is_attached" {
  depends_on = [
    null_resource.pre_check_auto_scaling_policies_target_tracking_scaling_predefined_resource_label_tg_name_valid
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in var.auto_scaling_config :
          [
            for key_pol, value_pol in value.policies.auto_scaling_policies :
            false 
            if (
              (
                value_pol.target_tracking_scaling != null
              ) && (
                value_pol.target_tracking_scaling.predefined_metric != null
              ) && (
                value_pol.target_tracking_scaling.predefined_metric.resource_label != null
              ) && (
                ! contains(
                  local.__auto_scaling_groups_tg_attachment_per_asg[key],
                  value_pol.target_tracking_scaling.predefined_metric.resource_label.target_group_name
                )
              )
            )
          ]
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups donde se han indicado políticas de autoescalado de tipo target_tracking_scaling, se ha dado un valor incorrecto a la propiedad target_tracking_scaling.predefined_metric.resource_label.target_group_name , debe ser el nombre de uno de los Target Groups que estén enlazados al ASG que está siendo definido ."
    }
  }
}

resource "null_resource" "pre_check_auto_scaling_policies_target_tracking_scaling_predefined_resource_label_lb_name_valid" {
  depends_on = [
    null_resource.pre_check_auto_scaling_policies_target_tracking_scaling_predefined_resource_label_tg_name_is_attached
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in var.auto_scaling_config :
          [
            for key_pol, value_pol in value.policies.auto_scaling_policies :
            false 
            if (
              (
                value_pol.target_tracking_scaling != null
              ) && (
                value_pol.target_tracking_scaling.predefined_metric != null
              ) && (
                value_pol.target_tracking_scaling.predefined_metric.resource_label != null
              ) && (
                ! contains(
                  keys(local.__application_load_balancers_map),
                  value_pol.target_tracking_scaling.predefined_metric.resource_label.load_balancer_name 
                )
              )
            )
          ]
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups donde se han indicado políticas de autoescalado de tipo target_tracking_scaling, se ha dado un valor incorrecto a la propiedad target_tracking_scaling.predefined_metric.resource_label.load_balancer_name , debe ser el nombre de un Application Load Balancer ."
    }
  }
}

resource "null_resource" "pre_check_auto_scaling_policies_target_tracking_scaling_predefined_resource_label_lb_name_is_attached" {
  depends_on = [
    null_resource.pre_check_auto_scaling_policies_target_tracking_scaling_predefined_resource_label_lb_name_valid
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in var.auto_scaling_config :
          [
            for key_pol, value_pol in value.policies.auto_scaling_policies :
            false 
            if (
              (
                value_pol.target_tracking_scaling != null
              ) && (
                value_pol.target_tracking_scaling.predefined_metric != null
              ) && (
                value_pol.target_tracking_scaling.predefined_metric.resource_label != null
              ) && (
                ! contains(
                  local.__target_groups_per_lb_map[
                    value_pol.target_tracking_scaling.predefined_metric.resource_label.load_balancer_name
                  ],
                  value_pol.target_tracking_scaling.predefined_metric.resource_label.target_group_name
                )
              )
            )
          ]
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups donde se han indicado políticas de autoescalado de tipo target_tracking_scaling, se ha dado un valor incorrecto a la propiedad target_tracking_scaling.predefined_metric.resource_label.load_balancer_name , debe ser el nombre de uno de los Load Balancers a los que el TG indicado en target_tracking_scaling.predefined_metric.resource_label.target_group_name esté enlazado."
    }
  }
}

resource "null_resource" "pre_check_auto_scaling_policies_target_tracking_scaling_custom_metric_at_least_one_metric" {
  depends_on = [
    null_resource.pre_check_auto_scaling_policies_target_tracking_scaling_predefined_resource_label_lb_name_is_attached
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in local.__auto_scaling_policies_target_tracking_scaling_custom_metrics_map :
          false 
          if (
            length(value.target_tracking_scaling.custom_metrics) == 0
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups donde se han indicado políticas de autoescalado de tipo target_tracking_scaling, no se ha proporcionado ningún objeto en target_tracking_scaling.custom_metrics , este list no debe estar vacío, debe tener al menos una métrica declarada."
    }
  }
}

resource "null_resource" "pre_check_auto_scaling_policies_target_tracking_scaling_only_one_custom_metric_returns_data" {
  depends_on = [
    null_resource.pre_check_auto_scaling_policies_target_tracking_scaling_custom_metric_at_least_one_metric
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in local.__auto_scaling_policies_target_tracking_scaling_custom_metrics_map :
          false 
          if (
            length([
              for i in value.target_tracking_scaling.custom_metrics : 
              i 
              if (
                i.return_data == true
              )
            ]) != 1
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups donde se han indicado políticas de autoescalado de tipo target_tracking_scaling, y se ha utilizado target_tracking_scaling.custom_metrics . Sin embargo, o bien más de un objeto o bien ninguno de los declarado en dicho list tiene su propiedad return_data = true . Uno y solo uno de dichos objetos en un mismo array debe retornar datos."
    }
  }
}

resource "null_resource" "pre_check_auto_scaling_policies_target_tracking_scaling_custom_metric_stat_or_expression" {
  depends_on = [
    null_resource.pre_check_auto_scaling_policies_target_tracking_scaling_only_one_custom_metric_returns_data
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in local.__auto_scaling_policies_target_tracking_scaling_map : 
          [
            for i in value.target_tracking_scaling.custom_metrics :
            false
            if (
              (
                (
                  i.metric_stat != null
                ) && (
                  i.expression != null
                )
              ) || (
                (
                  i.metric_stat == null
                ) && (
                  i.expression == null
                )
              )
            )
          ]
          if (
            value.target_tracking_scaling.custom_metrics != null
          )
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups donde se han indicado políticas de autoescalado de tipo target_tracking_scaling, se ha proporcionado una configuración incorrecta en custom_metrics: la propiedad target_tracking_scaling.custom_metrics[*].expression no debe tener valor al mismo tiempo que el objeto target_tracking_scaling.custom_metrics[*].metric_stat , pero es necesario indicar uno de ellos."
    }
  }
}

resource "null_resource" "pre_check_auto_scaling_policies_target_tracking_scaling_custom_metric_unique_id" {
  depends_on = [
    null_resource.pre_check_auto_scaling_policies_target_tracking_scaling_custom_metric_stat_or_expression
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in local.__auto_scaling_policies_target_tracking_scaling_custom_metrics_map :
          false 
          if (
            length([
              for i in value.target_tracking_scaling.custom_metrics :
              i.id 
            ]) != length(toset([
              for i in value.target_tracking_scaling.custom_metrics :
              i.id 
            ]))
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups donde se han indicado políticas de autoescalado de tipo target_tracking_scaling, se ha proporcionado una configuración incorrecta en custom_metrics: la propiedad target_tracking_scaling.custom_metrics[*].id no puede repetirse entre ninguno de los objetos declarados en el list target_tracking_scaling.custom_metrics ."
    }
  }
}

resource "null_resource" "pre_check_auto_scaling_policies_target_tracking_scaling_custom_metric_period_value" {
  depends_on = [
    null_resource.pre_check_auto_scaling_policies_target_tracking_scaling_custom_metric_unique_id
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in local.__auto_scaling_policies_target_tracking_scaling_custom_metrics_map :
          [
            for i in value.target_tracking_scaling.custom_metrics :
            false 
            if (
              (
                i.metric_stat != null
              ) && (
                ! contains(
                  local.auto_scaling_policies_custom_metrics_period_allowed_values,
                  i.metric_stat.period
                )
              )
            )
          ]
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups donde se han indicado políticas de autoescalado de tipo target_tracking_scaling, se ha proporcionado un valor inapropiado en la propiedad target_tracking_scaling.custom_metrics[*].metric_stat.period . Los valores permitidos son: ${join(",", local.auto_scaling_policies_custom_metrics_period_allowed_values)} ."
    }
  }
}

resource "null_resource" "pre_check_auto_scaling_policies_target_tracking_scaling_custom_metric_stat_value" {
  depends_on = [
    null_resource.pre_check_auto_scaling_policies_target_tracking_scaling_custom_metric_period_value
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in local.__auto_scaling_policies_target_tracking_scaling_custom_metrics_map :
          [
            for i in value.target_tracking_scaling.custom_metrics :
            false 
            if (
              (
                i.metric_stat != null
              ) && (
                ! contains(
                  local.auto_scaling_policies_custom_metrics_stat_allowed_values,
                  i.metric_stat.stat
                )
              )
            )
          ]
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups donde se han indicado políticas de autoescalado de tipo target_tracking_scaling, se ha proporcionado un valor inapropiado en la propiedad target_tracking_scaling.custom_metrics[*].metric_stat.stat . Los valores permitidos son: ${join(",", local.auto_scaling_policies_custom_metrics_stat_allowed_values)} ."
    }
  }
}

