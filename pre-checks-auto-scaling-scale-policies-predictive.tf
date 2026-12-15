##################################################
# AUTO SCALING - SCALING - POLICIES - PREDICTIVE SCALING
##################################################

resource "null_resource" "pre_check_auto_scaling_policies_predictive_conflict_with_desired_units" {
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
              length([
                for key_pol, value_pol in value.policies.predictive_policies :
                true 
                if (
                  value_pol.act_on_scaling
                )
              ]) > 0
            )
          )
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups, la propiedad capacity.desired_units , con que se decide utilizar escalado manual, no debe tener valor mientras se ha declarado al menos una política de autoescalado predictiva que actúa sobre el escalado en policies.predictive_policies ."
    }
  }
}

resource "null_resource" "pre_check_auto_scaling_policies_predictive_at_most_one_policy_acts_on_scaling" {
  depends_on = [
    null_resource.pre_check_auto_scaling_policies_predictive_conflict_with_desired_units
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in var.auto_scaling_config :
          false 
          if (
            length([
              for key_pol, value_pol in value.policies.predictive_policies :
              true 
              if (
                value_pol.act_on_scaling
              )
            ]) > 1
          )
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups donde se han indicado políticas de autoescalado predictivas, más de una tiene su propiedad act_on_scaling valiendo true. Como máximo, una política predictiva puede actuar activamente sobre el escalado."
    }
  }
}

resource "null_resource" "pre_check_auto_scaling_policies_predictive_scheduling_buffer_time_value" {
  depends_on = [ 
    null_resource.pre_check_auto_scaling_policies_predictive_at_most_one_policy_acts_on_scaling
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in var.auto_scaling_config :
          [
            for key_pol, value_pol in value.policies.predictive_policies :
            false 
            if (
              value_pol.scheduling_buffer_time != null 
            ) && (
              value_pol.scheduling_buffer_time < 0
            )
          ]
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups donde se han indicado políticas de autoescalado predictivas, alguna tiene su propiedad scheduling_buffer_time con un valor negativo . En caso de dársele valor, debe ser 0 ó positivo."
    }
  }
}

resource "null_resource" "pre_check_auto_scaling_policies_predictive_forecast_reaching_max_capacity_behavior_value" {
  depends_on = [ 
    null_resource.pre_check_auto_scaling_policies_predictive_scheduling_buffer_time_value
  ]
  
  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in local.__auto_scaling_policies_predictive_scaling_map :
          false 
          if (
            ! contains(
              local.auto_scaling_policies_predictive_scaling_forecast_reaching_max_capacity_behavior_allowed_values,
              value.forecast_reaching_max_capacity.behavior
            )            
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups donde se han indicado políticas de autoescalado predictivas, en alguna la propiedad forecast_reaching_max_capacity.behavior tiene un valor inválido. Los valores permitidos son: ${join(",", local.auto_scaling_policies_predictive_scaling_forecast_reaching_max_capacity_behavior_allowed_values)} ."
    }
  }
}

resource "null_resource" "pre_check_auto_scaling_policies_predictive_forecast_reaching_max_capacity_buffer_value" {
  depends_on = [ 
    null_resource.pre_check_auto_scaling_policies_predictive_forecast_reaching_max_capacity_behavior_value
  ]
  
  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in local.__auto_scaling_policies_predictive_scaling_map :
          false 
          if (
            (
              value.forecast_reaching_max_capacity.buffer != null
            ) && (
              (
                value.forecast_reaching_max_capacity.buffer < 0
              ) || (
                value.forecast_reaching_max_capacity.buffer > 100
              )
            ) 
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups donde se han indicado políticas de autoescalado predictivas, en alguna la propiedad forecast_reaching_max_capacity.buffer tiene un valor inválido. Su valor debe estar entre 0 y 100."
    }
  }
}

resource "null_resource" "pre_check_auto_scaling_policies_predictive_metric_config_load_and_scaling_spec_have_value_together" {
  depends_on = [ 
    null_resource.pre_check_auto_scaling_policies_predictive_forecast_reaching_max_capacity_buffer_value
  ]
  
  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in local.__auto_scaling_policies_predictive_scaling_map :
          false 
          if (
            (
              (
                value.metric_config.load_spec != null
              ) && (
                value.metric_config.scaling_spec == null
              )
            ) || (
              (
                value.metric_config.scaling_spec != null
              ) && (
                value.metric_config.load_spec == null
              )
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups donde se han indicado políticas de autoescalado predictivas, en alguna la definición de las métricas no es correcta. Si se da valor a uno de los objetos metric_config.load_spec ó metric_config.scaling_spec , es necesario dar valor también al otro, no se les puede separar."
    }
  }
}

resource "null_resource" "pre_check_auto_scaling_policies_predictive_metric_config_pair_spec_exclusive_to_load_and_scaling_spec" {
  depends_on = [ 
    null_resource.pre_check_auto_scaling_policies_predictive_metric_config_load_and_scaling_spec_have_value_together
  ]
  
  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in local.__auto_scaling_policies_predictive_scaling_map :
          false 
          if (
            (
              (
                value.metric_config.load_spec != null
              ) && (
                value.metric_config.pair_spec != null
              )
            ) || (
              (
                value.metric_config.scaling_spec != null
              ) && (
                value.metric_config.pair_spec != null
              )
            ) || (
              (
                value.metric_config.pair_spec != null
              ) && (
                (
                  value.metric_config.scaling_spec != null
                ) || (
                  value.metric_config.load_spec != null
                )
              )
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups donde se han indicado políticas de autoescalado predictivas, en alguna la definición de las métricas no es correcta. Si se da valor a uno de los objetos metric_config.load_spec ó metric_config.scaling_spec , no es posible dar valor a metric_config.pair_spec , y viceversa. El primer par de objetos no puede convivir con el último en la misma declaración de una política."
    }
  }
}

##################################################
# AUTO SCALING - SCALING - POLICIES - PREDICTIVE SCALING - LOAD SPEC
##################################################

resource "null_resource" "pre_check_auto_scaling_policies_predictive_metric_config_load_spec_predefined_exclusive_with_custom" {
  depends_on = [ 
    null_resource.pre_check_auto_scaling_policies_predictive_metric_config_pair_spec_exclusive_to_load_and_scaling_spec
  ]
  
  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in local.__auto_scaling_policies_predictive_scaling_map :
          false 
          if (
            (
              value.metric_config.load_spec != null
            ) && (
              (
                (
                  value.metric_config.load_spec.predefined != null
                ) && (
                  value.metric_config.load_spec.custom_data_queries != null
                )
              ) || (
                (
                  value.metric_config.load_spec.predefined == null
                ) && (
                  value.metric_config.load_spec.custom_data_queries == null
                )
              )
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups donde se han indicado políticas de autoescalado predictivas, en alguna la definición de las métricas no es correcta. Debe darse valor a uno de los objetos metric_config.load_spec.predefined ó metric_config.load_spec.custom_data_queries , pero no a ambos simultáneamente."
    }
  }
}

resource "null_resource" "pre_check_auto_scaling_policies_predictive_metric_config_load_spec_predefined_metric_type_value" {
  depends_on = [ 
    null_resource.pre_check_auto_scaling_policies_predictive_metric_config_load_spec_predefined_exclusive_with_custom
  ]
  
  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in local.__auto_scaling_policies_predictive_scaling_map :
          false 
          if (
            (
              value.metric_config.load_spec != null
            ) && (
              value.metric_config.load_spec.predefined != null
            ) && (
              ! contains(
                local.auto_scaling_policies_predictive_scaling_load_predefined_metric_type_allowed_values,
                value.metric_config.load_spec.predefined.metric_type
              )
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups donde se han indicado políticas de autoescalado predictivas, en alguna la propiedad metric_config.load_spec.predefined.metric_type no tiene un valor correcto , los valores permitidos son: ${join(",", local.auto_scaling_policies_predictive_scaling_load_predefined_metric_type_allowed_values)}"
    }
  }
}

resource "null_resource" "pre_check_auto_scaling_policies_predictive_metric_config_load_spec_predefined_resource_label_tg_name_valid" {
  depends_on = [
    null_resource.pre_check_auto_scaling_policies_predictive_metric_config_load_spec_predefined_metric_type_value
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in local.__auto_scaling_policies_predictive_scaling_map :
          false 
          if (
            (
              value.metric_config.load_spec != null
            ) && (
              value.metric_config.load_spec.predefined != null
            ) && (
              value.metric_config.load_spec.predefined.resource_label != null
            ) && (
              ! contains(
                keys(var.target_group_config),
                value.metric_config.load_spec.predefined.resource_label.target_group_name
              )
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups donde se han indicado políticas de autoescalado predictivas, en alguna la propiedad metric_config.load_spec.predefined.resource_label.target_group_name no tiene un valor correcto , debe ser el nombre de uno de los Target Groups definidos en var.target_group_config ."
    }
  }
}

resource "null_resource" "pre_check_auto_scaling_policies_predictive_metric_config_load_spec_predefined_resource_label_tg_name_is_attached" {
  depends_on = [
    null_resource.pre_check_auto_scaling_policies_predictive_metric_config_load_spec_predefined_resource_label_tg_name_valid
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in local.__auto_scaling_policies_predictive_scaling_map :
          false 
          if (
            (
              value.metric_config.load_spec != null
            ) && (
              value.metric_config.load_spec.predefined != null
            ) && (
              value.metric_config.load_spec.predefined.resource_label != null
            ) && (
              ! contains(
                local.__auto_scaling_groups_tg_attachment_per_asg[value.auto_scaling_group_name],
                value.metric_config.load_spec.predefined.resource_label.target_group_name
              )
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups donde se han indicado políticas de autoescalado predictivas, en alguna la propiedad metric_config.load_spec.predefined.resource_label.target_group_name no tiene un valor correcto , debe ser el nombre de uno de los Target Groups que estén enlazados al ASG que está siendo definido ."
    }
  }
}

resource "null_resource" "pre_check_auto_scaling_policies_predictive_metric_config_load_spec_predefined_resource_label_lb_name_valid" {
  depends_on = [
    null_resource.pre_check_auto_scaling_policies_predictive_metric_config_load_spec_predefined_resource_label_tg_name_is_attached
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in local.__auto_scaling_policies_predictive_scaling_map :
          false 
          if (
            (
              value.metric_config.load_spec != null
            ) && (
              value.metric_config.load_spec.predefined != null
            ) && (
              value.metric_config.load_spec.predefined.resource_label != null
            ) && (
              ! contains(
                keys(local.__application_load_balancers_map),
                value.metric_config.load_spec.predefined.resource_label.load_balancer_name
              )
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups donde se han indicado políticas de autoescalado predictivas, en alguna la propiedad metric_config.load_spec.predefined.resource_label.load_balancer_name no tiene un valor correcto , debe ser el nombre de un Application Load Balancer."
    }
  }
}

resource "null_resource" "pre_check_auto_scaling_policies_predictive_metric_config_load_spec_predefined_resource_label_lb_name_is_attached" {
  depends_on = [
    null_resource.pre_check_auto_scaling_policies_predictive_metric_config_load_spec_predefined_resource_label_lb_name_valid
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in local.__auto_scaling_policies_predictive_scaling_map :
          false 
          if (
            (
              value.metric_config.load_spec != null
            ) && (
              value.metric_config.load_spec.predefined != null
            ) && (
              value.metric_config.load_spec.predefined.resource_label != null
            ) && (
              ! contains(
                local.__target_groups_per_lb_map[
                  value.metric_config.load_spec.predefined.resource_label.load_balancer_name
                ],
                value.metric_config.load_spec.predefined.resource_label.target_group_name
              )
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups donde se han indicado políticas de autoescalado predictivas, en alguna la propiedad metric_config.load_spec.predefined.resource_label.load_balancer_name no tiene un valor correcto , debe ser el nombre de uno de los Load Balancers a los que el TG indicado en metric_config.load_spec.predefined.resource_label.target_group_name esté enlazado."
    }
  }
}

resource "null_resource" "pre_check_auto_scaling_policies_predictive_metric_config_load_spec_custom_data_queries_list_length" {
  depends_on = [ 
    null_resource.pre_check_auto_scaling_policies_predictive_metric_config_load_spec_predefined_resource_label_lb_name_is_attached
  ]
  
  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in local.__auto_scaling_policies_predictive_scaling_map :
          false 
          if (
            (
              value.metric_config.load_spec != null
            ) && (
              value.metric_config.load_spec.custom_data_queries != null
            ) && (
              (
                length(value.metric_config.load_spec.custom_data_queries) < 1
              ) || (
                length(value.metric_config.load_spec.custom_data_queries) > 10
              )
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups donde se han indicado políticas de autoescalado predictivas, en alguna la definición de las métricas no es correcta. Cuando se utiliza metric_config.load_spec.custom_data_queries , esta lista debe tener al menos un objeto de métrica declarado, y no más de 10."
    }
  }
}

resource "null_resource" "pre_check_auto_scaling_policies_predictive_metric_config_load_spec_custom_data_queries_id_unique" {
  depends_on = [ 
    null_resource.pre_check_auto_scaling_policies_predictive_metric_config_load_spec_custom_data_queries_list_length
  ]
  
  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in local.__auto_scaling_policies_predictive_scaling_map :
          false 
          if (
            (
              value.metric_config.load_spec != null
            ) && (
              value.metric_config.load_spec.custom_data_queries != null
            ) && (
              length([
                for i in value.metric_config.load_spec.custom_data_queries :
                i.id
              ]) != length(toset([
                for i in value.metric_config.load_spec.custom_data_queries :
                i.id
              ]))
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups donde se han indicado políticas de autoescalado predictivas, en alguna la definición de las métricas no es correcta. Cuando se utiliza metric_config.load_spec.custom_data_queries , dentro de una misma lista de objetos no debe repetirse la propiedad id ."
    }
  }
}

resource "null_resource" "pre_check_auto_scaling_policies_predictive_metric_config_load_spec_custom_data_queries_only_one_returns_data" {
  depends_on = [ 
    null_resource.pre_check_auto_scaling_policies_predictive_metric_config_load_spec_custom_data_queries_id_unique
  ]
  
  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in local.__auto_scaling_policies_predictive_scaling_map :
          false 
          if (
            (
              value.metric_config.load_spec != null
            ) && (
              value.metric_config.load_spec.custom_data_queries != null
            ) && (
              length([
                for i in value.metric_config.load_spec.custom_data_queries :
                true 
                if (
                  i.return_data
                )
              ]) != 1
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups donde se han indicado políticas de autoescalado predictivas, en alguna la definición de las métricas no es correcta. Cuando se utiliza metric_config.load_spec.custom_data_queries , solo puede haber uno de los objetos definidos en una misma lista con la propiedad return_data = true ."
    }
  }
}

resource "null_resource" "pre_check_auto_scaling_policies_predictive_metric_config_load_spec_custom_data_queries_expression_exclusive_with_metric_stat" {
  depends_on = [ 
    null_resource.pre_check_auto_scaling_policies_predictive_metric_config_load_spec_custom_data_queries_only_one_returns_data
  ]
  
  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in local.__auto_scaling_policies_predictive_scaling_map :
          false 
          if (
            (
              value.metric_config.load_spec != null
            ) && (
              value.metric_config.load_spec.custom_data_queries != null
            ) && (
              contains(
                [
                  for i in value.metric_config.load_spec.custom_data_queries :
                  false 
                  if (
                    (
                      (
                        i.expression != null
                      ) && (
                        i.metric_stat != null
                      )
                    ) || (
                      (
                        i.expression == null
                      ) && (
                        i.metric_stat == null
                      )
                    )
                  )
                ],
                false
              )
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups donde se han indicado políticas de autoescalado predictivas, en alguna la definición de las métricas no es correcta. Cuando se utiliza metric_config.load_spec.custom_data_queries , en alguno de los objetos del list se ha dado valor tanto a metric_config.load_spec.custom_data_queries[*].expression como a metric_config.load_spec.custom_data_queries[*].metric_stat , o no se ha dado valor a ninguno. Estos objetos son mútuamenente excluyentes, y debe darse valor solamente a uno de ellos."
    }
  }
}

resource "null_resource" "pre_check_auto_scaling_policies_predictive_metric_config_load_spec_custom_data_queries_metric_stat_value" {
  depends_on = [ 
    null_resource.pre_check_auto_scaling_policies_predictive_metric_config_load_spec_custom_data_queries_expression_exclusive_with_metric_stat
  ]
  
  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in local.__auto_scaling_policies_predictive_scaling_map :
          [
            for i in value.metric_config.load_spec.custom_data_queries :
            false 
            if (
              (
                i.metric_stat != null
              ) && (
                ! contains(
                  local.auto_scaling_policies_predictive_scaling_custom_data_queries_metrics_stat_allowed_values,
                  i.metric_stat.stat
                )
              )
            )
          ] 
          if (
            (
              value.metric_config.load_spec != null
            ) && (
              value.metric_config.load_spec.custom_data_queries != null
            )
          )
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups donde se han indicado políticas de autoescalado predictivas, en alguna la definición de las métricas no es correcta. Cuando se utiliza metric_config.load_spec.custom_data_queries , en alguno de los objetos del list se ha dado un valor inválido a la propiedad metric_config.load_spec.custom_data_queries[*].metric_stat.stat . Los valores permitidos son: ${join(",", local.auto_scaling_policies_predictive_scaling_custom_data_queries_metrics_stat_allowed_values)} ."
    }
  }
}

##################################################
# AUTO SCALING - SCALING - POLICIES - PREDICTIVE SCALING - SCALING SPEC
##################################################

resource "null_resource" "pre_check_auto_scaling_policies_predictive_metric_config_scaling_spec_predefined_exclusive_with_custom" {
  depends_on = [ 
    null_resource.pre_check_auto_scaling_policies_predictive_metric_config_pair_spec_exclusive_to_load_and_scaling_spec
  ]
  
  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in local.__auto_scaling_policies_predictive_scaling_map :
          false 
          if (
            (
              value.metric_config.scaling_spec != null
            ) && (
              (
                (
                  value.metric_config.scaling_spec.predefined != null
                ) && (
                  value.metric_config.scaling_spec.custom_data_queries != null
                )
              ) || (
                (
                  value.metric_config.scaling_spec.predefined == null
                ) && (
                  value.metric_config.scaling_spec.custom_data_queries == null
                )
              )
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups donde se han indicado políticas de autoescalado predictivas, en alguna la definición de las métricas no es correcta. Debe darse valor a uno de los objetos metric_config.scaling_spec.predefined ó metric_config.scaling_spec.custom_data_queries , pero no a ambos simultáneamente."
    }
  }
}

resource "null_resource" "pre_check_auto_scaling_policies_predictive_metric_config_scaling_spec_predefined_metric_type_value" {
  depends_on = [ 
    null_resource.pre_check_auto_scaling_policies_predictive_metric_config_scaling_spec_predefined_exclusive_with_custom
  ]
  
  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in local.__auto_scaling_policies_predictive_scaling_map :
          false 
          if (
            (
              value.metric_config.scaling_spec != null
            ) && (
              value.metric_config.scaling_spec.predefined != null
            ) && (
              ! contains(
                local.auto_scaling_policies_predictive_scaling_scaling_predefined_metric_type_allowed_values,
                value.metric_config.scaling_spec.predefined.metric_type
              )
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups donde se han indicado políticas de autoescalado predictivas, en alguna la propiedad metric_config.scaling_spec.predefined.metric_type no tiene un valor correcto , los valores permitidos son: ${join(",", local.auto_scaling_policies_predictive_scaling_scaling_predefined_metric_type_allowed_values)}"
    }
  }
}

resource "null_resource" "pre_check_auto_scaling_policies_predictive_metric_config_scaling_spec_predefined_resource_label_tg_name_valid" {
  depends_on = [
    null_resource.pre_check_auto_scaling_policies_predictive_metric_config_scaling_spec_predefined_metric_type_value
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in local.__auto_scaling_policies_predictive_scaling_map :
          false 
          if (
            (
              value.metric_config.scaling_spec != null
            ) && (
              value.metric_config.scaling_spec.predefined != null
            ) && (
              value.metric_config.scaling_spec.predefined.resource_label != null
            ) && (
              ! contains(
                keys(var.target_group_config),
                value.metric_config.scaling_spec.predefined.resource_label.target_group_name
              )
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups donde se han indicado políticas de autoescalado predictivas, en alguna la propiedad metric_config.scaling_spec.predefined.resource_label.target_group_name no tiene un valor correcto , debe ser el nombre de uno de los Target Groups definidos en var.target_group_config ."
    }
  }
}

resource "null_resource" "pre_check_auto_scaling_policies_predictive_metric_config_scaling_spec_predefined_resource_label_tg_name_is_attached" {
  depends_on = [
    null_resource.pre_check_auto_scaling_policies_predictive_metric_config_scaling_spec_predefined_resource_label_tg_name_valid
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in local.__auto_scaling_policies_predictive_scaling_map :
          false
          if (
            (
              value.metric_config.scaling_spec != null
            ) && (
              value.metric_config.scaling_spec.predefined != null
            ) && (
              value.metric_config.scaling_spec.predefined.resource_label != null
            ) && (
              ! contains(
                local.__auto_scaling_groups_tg_attachment_per_asg[value.auto_scaling_group_name],
                value.metric_config.scaling_spec.predefined.resource_label.target_group_name
              )
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups donde se han indicado políticas de autoescalado predictivas, en alguna la propiedad metric_config.scaling_spec.predefined.resource_label.target_group_name no tiene un valor correcto , debe ser el nombre de uno de los Target Groups que estén enlazados al ASG que está siendo definido ."
    }
  }
}

resource "null_resource" "pre_check_auto_scaling_policies_predictive_metric_config_scaling_spec_predefined_resource_label_lb_name_valid" {
  depends_on = [
    null_resource.pre_check_auto_scaling_policies_predictive_metric_config_scaling_spec_predefined_resource_label_tg_name_is_attached
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in local.__auto_scaling_policies_predictive_scaling_map :
          false 
          if (
            (
              value.metric_config.scaling_spec != null
            ) && (
              value.metric_config.scaling_spec.predefined != null
            ) && (
              value.metric_config.scaling_spec.predefined.resource_label != null
            ) && (
              ! contains(
                keys(local.__application_load_balancers_map),
                value.metric_config.scaling_spec.predefined.resource_label.load_balancer_name
              )
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups donde se han indicado políticas de autoescalado predictivas, en alguna la propiedad metric_config.scaling_spec.predefined.resource_label.load_balancer_name no tiene un valor correcto , debe ser el nombre de un Application Load Balancer ."
    }
  }
}

resource "null_resource" "pre_check_auto_scaling_policies_predictive_metric_config_scaling_spec_predefined_resource_label_lb_name_is_attached" {
  depends_on = [
    null_resource.pre_check_auto_scaling_policies_predictive_metric_config_scaling_spec_predefined_resource_label_lb_name_valid
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in local.__auto_scaling_policies_predictive_scaling_map :
          false 
          if (
            (
              value.metric_config.scaling_spec != null
            ) && (
              value.metric_config.scaling_spec.predefined != null
            ) && (
              value.metric_config.scaling_spec.predefined.resource_label != null
            ) && (
              ! contains(
                local.__target_groups_per_lb_map[
                  value.metric_config.scaling_spec.predefined.resource_label.load_balancer_name
                ],
                value.metric_config.scaling_spec.predefined.resource_label.target_group_name
              )
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups donde se han indicado políticas de autoescalado predictivas, en alguna la propiedad metric_config.scaling_spec.predefined.resource_label.load_balancer_name no tiene un valor correcto , debe ser el nombre de uno de los Load Balancers a los que el TG indicado en metric_config.scaling_spec.predefined.resource_label.target_group_name esté enlazado."
    }
  }
}

resource "null_resource" "pre_check_auto_scaling_policies_predictive_metric_config_scaling_spec_custom_data_queries_list_length" {
  depends_on = [ 
    null_resource.pre_check_auto_scaling_policies_predictive_metric_config_scaling_spec_predefined_resource_label_lb_name_is_attached
  ]
  
  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in local.__auto_scaling_policies_predictive_scaling_map :
          false 
          if (
            (
              value.metric_config.scaling_spec != null
            ) && (
              value.metric_config.scaling_spec.custom_data_queries != null
            ) && (
              (
                length(value.metric_config.scaling_spec.custom_data_queries) < 1
              ) || (
                length(value.metric_config.scaling_spec.custom_data_queries) > 10
              )
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups donde se han indicado políticas de autoescalado predictivas, en alguna la definición de las métricas no es correcta. Cuando se utiliza metric_config.scaling_spec.custom_data_queries , esta lista debe tener al menos un objeto de métrica declarado, y no más de 10."
    }
  }
}

resource "null_resource" "pre_check_auto_scaling_policies_predictive_metric_config_scaling_spec_custom_data_queries_id_unique" {
  depends_on = [ 
    null_resource.pre_check_auto_scaling_policies_predictive_metric_config_scaling_spec_custom_data_queries_list_length
  ]
  
  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in local.__auto_scaling_policies_predictive_scaling_map :
          false 
          if (
            (
              value.metric_config.scaling_spec != null
            ) && (
              value.metric_config.scaling_spec.custom_data_queries != null
            ) && (
              length([
                for i in value.metric_config.scaling_spec.custom_data_queries :
                i.id
              ]) != length(toset([
                for i in value.metric_config.scaling_spec.custom_data_queries :
                i.id
              ]))
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups donde se han indicado políticas de autoescalado predictivas, en alguna la definición de las métricas no es correcta. Cuando se utiliza metric_config.scaling_spec.custom_data_queries , dentro de una misma lista de objetos no debe repetirse la propiedad id ."
    }
  }
}

resource "null_resource" "pre_check_auto_scaling_policies_predictive_metric_config_scaling_spec_custom_data_queries_only_one_returns_data" {
  depends_on = [ 
    null_resource.pre_check_auto_scaling_policies_predictive_metric_config_scaling_spec_custom_data_queries_id_unique
  ]
  
  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in local.__auto_scaling_policies_predictive_scaling_map :
          false 
          if (
            (
              value.metric_config.scaling_spec != null
            ) && (
              value.metric_config.scaling_spec.custom_data_queries != null
            ) && (
              length([
                for i in value.metric_config.scaling_spec.custom_data_queries :
                true 
                if (
                  i.return_data
                )
              ]) != 1
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups donde se han indicado políticas de autoescalado predictivas, en alguna la definición de las métricas no es correcta. Cuando se utiliza metric_config.scaling_spec.custom_data_queries , solo puede haber uno de los objetos definidos en una misma lista con la propiedad return_data = true ."
    }
  }
}

resource "null_resource" "pre_check_auto_scaling_policies_predictive_metric_config_scaling_spec_custom_data_queries_expression_exclusive_with_metric_stat" {
  depends_on = [ 
    null_resource.pre_check_auto_scaling_policies_predictive_metric_config_scaling_spec_custom_data_queries_only_one_returns_data
  ]
  
  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in local.__auto_scaling_policies_predictive_scaling_map :
          false 
          if (
            (
              value.metric_config.scaling_spec != null
            ) && (
              value.metric_config.scaling_spec.custom_data_queries != null
            ) && (
              contains(
                [
                  for i in value.metric_config.scaling_spec.custom_data_queries :
                  false 
                  if (
                    (
                      (
                        i.expression != null
                      ) && (
                        i.metric_stat != null
                      )
                    ) || (
                      (
                        i.expression == null
                      ) && (
                        i.metric_stat == null
                      )
                    )
                  )
                ],
                false
              )
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups donde se han indicado políticas de autoescalado predictivas, en alguna la definición de las métricas no es correcta. Cuando se utiliza metric_config.scaling_spec.custom_data_queries , en alguno de los objetos del list se ha dado valor tanto a metric_config.scaling_spec.custom_data_queries[*].expression como a metric_config.scaling_spec.custom_data_queries[*].metric_stat , o no se ha dado valor a ninguno. Estos objetos son mútuamenente excluyentes, y debe darse valor solamente a uno de ellos."
    }
  }
}

resource "null_resource" "pre_check_auto_scaling_policies_predictive_metric_config_scaling_spec_custom_data_queries_metric_stat_value" {
  depends_on = [ 
    null_resource.pre_check_auto_scaling_policies_predictive_metric_config_scaling_spec_custom_data_queries_expression_exclusive_with_metric_stat
  ]
  
  lifecycle {
    precondition {
      condition = ! contains(
        flatten([
          for key, value in local.__auto_scaling_policies_predictive_scaling_map :
          [
            for i in value.metric_config.scaling_spec.custom_data_queries :
            false 
            if (
              (
                i.metric_stat != null
              ) && (
                ! contains(
                  local.auto_scaling_policies_predictive_scaling_custom_data_queries_metrics_stat_allowed_values,
                  i.metric_stat.stat
                )
              )
            )
          ] 
          if (
            (
              value.metric_config.scaling_spec != null
            ) && (
              value.metric_config.scaling_spec.custom_data_queries != null
            )
          )
        ]),
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups donde se han indicado políticas de autoescalado predictivas, en alguna la definición de las métricas no es correcta. Cuando se utiliza metric_config.scaling_spec.custom_data_queries , en alguno de los objetos del list se ha dado un valor inválido a la propiedad metric_config.scaling_spec.custom_data_queries[*].metric_stat.stat . Los valores permitidos son: ${join(",", local.auto_scaling_policies_predictive_scaling_custom_data_queries_metrics_stat_allowed_values)} ."
    }
  }
}

##################################################
# AUTO SCALING - SCALING - POLICIES - PREDICTIVE SCALING - PAIR SPEC
##################################################

resource "null_resource" "pre_check_auto_scaling_policies_predictive_metric_config_pair_spec_metric_type_value" {
  depends_on = [ 
    null_resource.pre_check_auto_scaling_policies_predictive_metric_config_pair_spec_exclusive_to_load_and_scaling_spec
  ]
  
  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in local.__auto_scaling_policies_predictive_scaling_map :
          false 
          if (
            (
              value.metric_config.pair_spec != null
            ) && (
              ! contains(
                local.auto_scaling_policies_predictive_scaling_pair_spec_metric_type_allowed_values,
                value.metric_config.pair_spec.metric_type
              )
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups donde se han indicado políticas de autoescalado predictivas, en alguna la propiedad metric_config.pair_spec.metric_type no tiene un valor correcto , los valores permitidos son: ${join(",", local.auto_scaling_policies_predictive_scaling_scaling_predefined_metric_type_allowed_values)}"
    }
  }
}

resource "null_resource" "pre_check_auto_scaling_policies_predictive_metric_config_pair_spec_resource_label_tg_name_valid" {
  depends_on = [
    null_resource.pre_check_auto_scaling_policies_predictive_metric_config_pair_spec_metric_type_value
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in local.__auto_scaling_policies_predictive_scaling_map :
          false 
          if (
            (
              value.metric_config.pair_spec != null
            ) && (
              value.metric_config.pair_spec != null
            ) && (
              value.metric_config.pair_spec.resource_label != null
            ) && (
              ! contains(
                keys(var.target_group_config),
                value.metric_config.pair_spec.resource_label.target_group_name
              )
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups donde se han indicado políticas de autoescalado predictivas, en alguna la propiedad metric_config.pair_spec.resource_label.target_group_name no tiene un valor correcto , debe ser el nombre de uno de los Target Groups definidos en var.target_group_config ."
    }
  }
}

resource "null_resource" "pre_check_auto_scaling_policies_predictive_metric_config_pair_spec_resource_label_tg_name_is_attached" {
  depends_on = [
    null_resource.pre_check_auto_scaling_policies_predictive_metric_config_pair_spec_resource_label_tg_name_valid
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in local.__auto_scaling_policies_predictive_scaling_map :
          false 
          if (
            (
              value.metric_config.pair_spec != null
            ) && (
              value.metric_config.pair_spec != null
            ) && (
              value.metric_config.pair_spec.resource_label != null
            ) && (
              ! contains(
                local.__auto_scaling_groups_tg_attachment_per_asg[value.auto_scaling_group_name],
                value.metric_config.pair_spec.resource_label.target_group_name
              )
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups donde se han indicado políticas de autoescalado predictivas, en alguna la propiedad metric_config.pair_spec.resource_label.target_group_name no tiene un valor correcto , debe ser el nombre de uno de los Target Groups que estén enlazados al ASG que está siendo definido ."
    }
  }
}

resource "null_resource" "pre_check_auto_scaling_policies_predictive_metric_config_pair_spec_resource_label_lb_name_valid" {
  depends_on = [
    null_resource.pre_check_auto_scaling_policies_predictive_metric_config_pair_spec_resource_label_tg_name_is_attached
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in local.__auto_scaling_policies_predictive_scaling_map :
          false 
          if (
            (
              value.metric_config.pair_spec != null
            ) && (
              value.metric_config.pair_spec != null
            ) && (
              value.metric_config.pair_spec.resource_label != null
            ) && (
              ! contains(
                keys(local.__application_load_balancers_map),
                value.metric_config.pair_spec.resource_label.load_balancer_name
              )
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups donde se han indicado políticas de autoescalado predictivas, en alguna la propiedad metric_config.pair_spec.resource_label.load_balancer_name no tiene un valor correcto , debe ser el nombre de un Application Load Balancer."
    }
  }
}

resource "null_resource" "pre_check_auto_scaling_policies_predictive_metric_config_pair_spec_resource_label_lb_name_is_attached" {
  depends_on = [
    null_resource.pre_check_auto_scaling_policies_predictive_metric_config_pair_spec_resource_label_lb_name_valid
  ]

  lifecycle {
    precondition {
      condition = ! contains(
        [
          for key, value in local.__auto_scaling_policies_predictive_scaling_map :
          false 
          if (
            (
              value.metric_config.pair_spec != null
            ) && (
              value.metric_config.pair_spec != null
            ) && (
              value.metric_config.pair_spec.resource_label != null
            ) && (
              ! contains(
                local.__target_groups_per_lb_map[
                  value.metric_config.pair_spec.resource_label.load_balancer_name
                ],
                value.metric_config.pair_spec.resource_label.target_group_name
              )
            )
          )
        ],
        false 
      )

      error_message = "ERROR: en la configuración de alguno de los Auto Scaling Groups donde se han indicado políticas de autoescalado predictivas, en alguna la propiedad metric_config.pair_spec.resource_label.load_balancer_name no tiene un valor correcto , debe ser el nombre de uno de los Load Balancers a los que el TG indicado en metric_config.pair_spec.resource_label.target_group_name esté enlazado."
    }
  }
}