locals {
  ##################################################
  # AUTO SCALING - SCALING - POLICIES - SIMPLE SCALING
  ##################################################

  # map que almacena las politicas de autoescalado de tipo simple_scaling, donde las claves son una concatenacion: <nombre_asg>_<nombre_politica>, con los objetos pulidos para ser introducidos en los recursos del provider AWS
  auto_scaling_policies_simple_scaling_map = (
    var.validate_only == false ?
      {
        for key, value in local.__auto_scaling_policies_simple_scaling_map :
        key => merge(
          value,
          value.simple_scaling,
          {
            policy_type = "SimpleScaling"

            adjustment = merge(
              value.simple_scaling.adjustment,
              {
                min_magnitude = (
                  # solo debe poder tener valor si type es PercentChangeInCapacity (pre check ya hecho), y en ese caso, si no se le inndica, el valor por defecto es 1
                  value.simple_scaling.adjustment.type == "PercentChangeInCapacity" ?
                    coalesce(
                      value.simple_scaling.adjustment.min_magnitude,
                      1
                    )
                  :
                    null
                )
              }
            )            

            cloudwatch_alarm = merge(
              value.simple_scaling.cloudwatch_alarm,
              {
                # si no se indica un nombre en los valores de entrada, se usa <nombre_asg>_<nombre_politica>_alarm
                name = (
                  value.simple_scaling.cloudwatch_alarm.name != null ?
                    value.simple_scaling.cloudwatch_alarm.name 
                  :
                    join(
                      "_",
                      [
                        key,
                        "alarm"
                      ]
                    )
                )

                custom_metrics = [
                  for i in value.simple_scaling.cloudwatch_alarm.custom_metrics :
                  merge(
                    i,
                    {
                      # en los valores de entrada se permite que metric_stat valga null, pero aqui no puede serlo, debe ser o bien un array con contenido (si en los valores de entrada se le ha dado valor), o un array vacio (si en las variables vale null)
                      metric_stat = (
                        i.metric_stat != null ?
                          [
                            merge(
                              i.metric_stat,
                              {
                                # es necesario organizar la informacion de las dimensiones de una manera diferente, si se le ha dado valor
                                dimensions = (
                                  i.metric_stat.dimensions != null ?
                                    {
                                      "${i.metric_stat.dimensions.name}" = "${i.metric_stat.dimensions.value}"
                                    }
                                  :
                                    null
                                )
                              }
                            )
                          ]
                        :
                          []
                      )
                    }
                  )
                ]

                actions_enabled = true

                tags = {
                  Name = (
                    value.simple_scaling.cloudwatch_alarm.name != null ?
                      value.simple_scaling.cloudwatch_alarm.name 
                    :
                      join(
                        "_",
                        [
                          key,
                          "alarm"
                        ]
                      )
                  )

                  auto_scaling_group_name = value.auto_scaling_group_name
                  policy_name = value.policy_name
                  policy_complete_name = key
                }
              }
            )
          }
        )
      }
    :
      {}
  )

  ##################################################
  # AUTO SCALING - SCALING - POLICIES - SIMPLE SCALING - ALARMS
  ##################################################

  # map donde se incluyen los objetos que representan las alarmas de cloudwatch a crear para las politicas de autoescalado de tipo simple_scaling
  auto_scaling_policies_simple_scaling_alarms_map = (
    # este valor depende de que se haya asegurado que los nombres de as metricas son unicos en todo el modulo
    null_resource.pre_check_auto_scaling_policies_simple_step_cloudwatch_alarms_names_unique != null ?
      {
        for key, value in local.auto_scaling_policies_simple_scaling_map :
        value.cloudwatch_alarm.name => merge(
          value.cloudwatch_alarm,
          {
            auto_scaling_group_name = value.auto_scaling_group_name
            policy_name = value.policy_name
            asg_pol_combined_name = key
          }
        )
      }
    : null
  )

  # un map donde las claves son los nombres de los ASGs y apuntan a maps, con los nombres de las alarmas de Cloudwatch enlazadas a politicas de autoescalado de dicho ASG de tipo simple_scaling 
  auto_scaling_policies_simple_scaling_alarms_per_asg = {
    for key, value in local.__auto_scaling_policies_simple_scaling_per_asg :
    key => {
      for key_pol, value_pol in value :
      local.auto_scaling_policies_simple_scaling_map[
        join(
          "_",
          [
            key,
            key_pol
          ]
        )
      ].cloudwatch_alarm.name => local.auto_scaling_policies_simple_scaling_map[
        join(
          "_",
          [
            key,
            key_pol
          ]
        )
      ].cloudwatch_alarm
      if (
        can(
          local.auto_scaling_policies_simple_scaling_map[
            join(
              "_",
              [
                key,
                key_pol
              ]
            )
          ]
        )
      )
    }
  }

  ##################################################
  # AUTO SCALING - SCALING - POLICIES - STEP SCALING
  ##################################################

  # map que almacena las politicas de autoescalado de tipo step_scaling, donde las claves son una concatenacion: <nombre_asg>_<nombre_politica>, con los objetos pulidos para ser introducidos en los recursos del provider AWS
  auto_scaling_policies_step_scaling_map = (
    var.validate_only == false ?
      {
        for key, value in local.__auto_scaling_policies_step_scaling_map :
        key => merge(
          value,
          value.step_scaling,
          {
            policy_type = "StepScaling"

            adjustment = merge(
              value.step_scaling.adjustment,
              {
                min_magnitude = (
                  # solo debe poder tener valor si type es PercentChangeInCapacity (pre check ya hecho), y en ese caso, si no se le inndica, el valor por defecto es 1
                  value.step_scaling.adjustment.type == "PercentChangeInCapacity" ?
                    coalesce(
                      value.step_scaling.adjustment.min_magnitude,
                      1
                    )
                  :
                    null
                )
              }
            )            

            cloudwatch_alarm = merge(
              value.step_scaling.cloudwatch_alarm,
              {
                # si no se indica un nombre en los valores de entrada, se usa <nombre_asg>_<nombre_politica>_alarm
                name = (
                  value.step_scaling.cloudwatch_alarm.name != null ?
                    value.step_scaling.cloudwatch_alarm.name 
                  :
                    join(
                      "_",
                      [
                        key,
                        "alarm"
                      ]
                    )
                )

                custom_metrics = [
                  for i in value.step_scaling.cloudwatch_alarm.custom_metrics :
                  merge(
                    i,
                    {
                      # en los valores de entrada se permite que metric_stat valga null, pero aqui no puede serlo, debe ser o bien un array con contenido (si en los valores de entrada se le ha dado valor), o un array vacio (si en las variables vale null)
                      metric_stat = (
                        i.metric_stat != null ?
                          [
                            merge(
                              i.metric_stat,
                              {
                                # es necesario organizar la informacion de las dimensiones de una manera diferente, si se le ha dado valor
                                dimensions = (
                                  i.metric_stat.dimensions != null ?
                                    {
                                      "${i.metric_stat.dimensions.name}" = "${i.metric_stat.dimensions.value}"
                                    }
                                  :
                                    null
                                )
                              }
                            )
                          ]
                        :
                          []
                      )
                    }
                  )
                ]

                actions_enabled = true

                tags = {
                  Name = (
                    value.step_scaling.cloudwatch_alarm.name != null ?
                      value.step_scaling.cloudwatch_alarm.name 
                    :
                      join(
                        "_",
                        [
                          key,
                          "alarm"
                        ]
                      )
                  )

                  auto_scaling_group_name = value.auto_scaling_group_name
                  policy_name = value.policy_name
                  policy_complete_name = key
                }
              }
            )
          }
        )
      }
    :
      {}
  )

  ##################################################
  # AUTO SCALING - SCALING - POLICIES - STEP SCALING - ALARMS
  ##################################################

  # map donde se incluyen los objetos que representan las alarmas de cloudwatch a crear para las politicas de autoescalado de tipo step_scaling
  auto_scaling_policies_step_scaling_alarms_map = (
    # este valor depende de que se haya asegurado que los nombres de as metricas son unicos en todo el modulo
    null_resource.pre_check_auto_scaling_policies_simple_step_cloudwatch_alarms_names_unique != null ?
      {
        for key, value in local.auto_scaling_policies_step_scaling_map :
        value.cloudwatch_alarm.name => merge(
          value.cloudwatch_alarm,
          {
            auto_scaling_group_name = value.auto_scaling_group_name
            policy_name = value.policy_name
            asg_pol_combined_name = key
          }
        )
      }
    : null
  )

  # un map donde las claves son los nombres de los ASGs y apuntan a maps, con los nombres de las alarmas de Cloudwatch enlazadas a politicas de autoescalado de dicho ASG de tipo simple_scaling 
  auto_scaling_policies_step_scaling_alarms_per_asg = {
    for key, value in local.__auto_scaling_policies_step_scaling_per_asg :
    key => {
      for key_pol, value_pol in value :
      local.auto_scaling_policies_step_scaling_map[
        join(
          "_",
          [
            key,
            key_pol
          ]
        )
      ].cloudwatch_alarm.name => local.auto_scaling_policies_step_scaling_map[
        join(
          "_",
          [
            key,
            key_pol
          ]
        )
      ].cloudwatch_alarm
      if (
        can(
          local.auto_scaling_policies_step_scaling_map[
            join(
              "_",
              [
                key,
                key_pol
              ]
            )
          ]
        )
      )
    }
  }

  ##################################################
  # AUTO SCALING - SCALING - POLICIES - TARGET TRACKING SCALING
  ##################################################

  # map que almacena las politicas de autoescalado de tipo target_tracking_scaling, donde las claves son una concatenacion: <nombre_asg>_<nombre_politica>, con los objetos pulidos para ser introducidos en los recursos del provider AWS
  auto_scaling_policies_target_tracking_scaling_map = (
    var.validate_only == false ?
      {
        for key, value in local.__auto_scaling_policies_target_tracking_scaling_map :
        key => merge(
          value,
          value.target_tracking_scaling,
          {
            policy_type = "TargetTrackingScaling"

            # como en los valores de entrada predefined_metric puede valer null, y la intencion es que sea pasado a un bloque dinamico, debemos hacer que si vale null, devuelva un array vacio
            predefined_metric = (
              value.target_tracking_scaling.predefined_metric != null ?
                [
                  # TODO resource_label hay que computarlo en el propio recurso porque requiere conocer los ARNs del target group y el LB,  y tener en cuenta que en este caso de target tracking, resource_label puede valer null
                  value.target_tracking_scaling.predefined_metric
                ]
              :
                []
            )

            # como en los valores de entrada custom_metrics puede valer null, y la intencion es que sea pasado a un bloque dinamico, debemos hacer que si vale null, devuelva un array vacio
            custom_metrics = (
              value.target_tracking_scaling.custom_metrics != null ?
                [
                  for i in value.target_tracking_scaling.custom_metrics :
                  merge(
                    i,
                    {
                      # como metric_stat puede ser null, y lo vamos a generar con un bloque dinamico, lo encapsulamos en un array
                      metric_stat = (
                        i.metric_stat != null ? 
                          [
                            merge(
                              i.metric_stat,
                              {
                                # como dimensions puede ser null, y lo vamos a generar con un bloque dinamico, lo encapsulamos en un array
                                dimensions = (
                                  i.metric_stat.dimensions != null ?
                                    [
                                      i.metric_stat.dimensions
                                    ]
                                  :
                                    []
                                )
                              }
                            )
                          ]
                        :
                          []
                      )
                    }
                  )
                ]
              :
                []
            )

            # este valor es pasado al bloque dinamico customized_metric_specification del recurso aws_autoscaling_policy, donde realmente no queremos proporcionar toda la configuracion, sino simplemente que se de una sola vuelta en caso de que el valor de entrada custom_metrics tenga valor
            custom_metric_enabled = (
              (
                value.target_tracking_scaling.custom_metrics != null ?
                  [1]
                :
                  []
              )
            )
          }
        )
      }
    :
      {}
  )
}