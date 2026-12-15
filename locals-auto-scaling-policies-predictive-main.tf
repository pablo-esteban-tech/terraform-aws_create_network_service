locals {
  ##################################################
  # AUTO SCALING - SCALING - POLICIES - PREDICTIVE SCALING
  ##################################################

  # map que almacena las politicas de autoescalado predictivas, donde las claves son una concatenacion: <nombre_asg>_<nombre_politica>, con los objetos pulidos para ser introducidos en los recursos del provider AWS
  auto_scaling_policies_predictive_scaling_map = (
    var.validate_only == false ?
      {
        for key, value in local.__auto_scaling_policies_predictive_scaling_map :
        key => merge(
          value,
          {
            policy_type = "PredictiveScaling"

            mode = (
              value.act_on_scaling == false ?
                "ForecastOnly"
              :
                "ForecastAndScale"
            )

            # las distintas maneras de configurar las metricas de la politica (custom load, predefined load, custom scaling, predefined scaling, predefined pair), en los valores de entrada están mapeados de una forma distinta, y debemos hacer que la configuracion introducida se traduzca correctamente a bloques dinamicos, encapsulando los valores que no sean null en arrays, o pasando arrays vacios en el resto de casos
            metric_config = {
              target_value = value.metric_config.target_value

              load_spec = {
                # en caso de que se use load_spec.custom, este valor es un array de una posicion, si no se usa, este valor es un array vacio que hace que no se ejecute el bloque dinamico correspondiente
                customized_load_metric_specification_enabled = (
                  (
                    (
                      value.metric_config.load_spec != null
                    ) && (
                      value.metric_config.load_spec.custom_data_queries != null
                    )
                  ) ?
                    [1]
                  :
                    []
                )

                # un array similar al de los valores de entrada con el mismo nombre, pero algunos valores se convierten en arrays de una ó 0 posiciones
                custom_data_queries = (
                  (
                    (
                      value.metric_config.load_spec != null
                    ) && (
                      value.metric_config.load_spec.custom_data_queries != null
                    )
                  ) ?
                    [
                      for i in value.metric_config.load_spec.custom_data_queries :
                      merge(
                        i,
                        {
                          metric_stat = (
                            i.metric_stat != null ?
                              [
                                merge(
                                  i.metric_stat,
                                  {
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

                # en caso de que se use load_spec.predefined, este valor es un array de una posicion, si no se usa, este valor es un array vacio que hace que no se ejecute el bloque dinamico correspondiente
                predefined = (
                  (
                    (
                      value.metric_config.load_spec != null
                    ) && (
                      value.metric_config.load_spec.predefined != null
                    )
                  ) ?
                    [
                      value.metric_config.load_spec.predefined
                    ]
                  :
                    []
                )
              }

              scaling_spec = {
                # en caso de que se use scaling_spec.custom, este valor es un array de una posicion, si no se usa, este valor es un array vacio que hace que no se ejecute el bloque dinamico correspondiente
                customized_scaling_metric_specification_enabled = (
                  (
                    (
                      value.metric_config.scaling_spec != null
                    ) && (
                      value.metric_config.scaling_spec.custom_data_queries != null
                    )
                  ) ?
                    [1]
                  :
                    []
                )

                # un array similar al de los valores de entrada con el mismo nombre, pero algunos valores se convierten en arrays de una ó 0 posiciones
                custom_data_queries = (
                  (
                    (
                      value.metric_config.scaling_spec != null
                    ) && (
                      value.metric_config.scaling_spec.custom_data_queries != null
                    )
                  ) ?
                    [
                      for i in value.metric_config.scaling_spec.custom_data_queries :
                      merge(
                        i,
                        {
                          metric_stat = (
                            i.metric_stat != null ?
                              [
                                merge(
                                  i.metric_stat,
                                  {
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

                # en caso de que se use scaling_spec.predefined, este valor es un array de una posicion, si no se usa, este valor es un array vacio que hace que no se ejecute el bloque dinamico correspondiente
                predefined = (
                  (
                    (
                      value.metric_config.scaling_spec != null
                    ) && (
                      value.metric_config.scaling_spec.predefined != null
                    )
                  ) ?
                    [
                      value.metric_config.scaling_spec.predefined
                    ]
                  :
                    []
                )
              }

              pair_spec = ( 
                value.metric_config.pair_spec != null ?
                  [
                    value.metric_config.pair_spec
                  ]
                :
                  []
              )
            }

            # como en los valores de entrada predefined_metric puede valer null, y la intencion es que sea pasado a un bloque dinamico, debemos hacer que si vale null, devuelva un array vacio
            # predefined_metric = (
            #   value.target_tracking_scaling.predefined_metric != null ?
            #     [
            #       # TODO resource_label hay que computarlo en el propio recurso porque requiere conocer los ARNs del target group y el LB,  y tener en cuenta que en este caso de target tracking, resource_label puede valer null
            #       value.target_tracking_scaling.predefined_metric
            #     ]
            #   :
            #     []
            # )

            # como en los valores de entrada custom_metrics puede valer null, y la intencion es que sea pasado a un bloque dinamico, debemos hacer que si vale null, devuelva un array vacio
            # custom_metrics = (
            #   value.target_tracking_scaling.custom_metrics != null ?
            #     [
            #       for i in value.target_tracking_scaling.custom_metrics :
            #       merge(
            #         i,
            #         {
            #           # como metric_stat puede ser null, y lo vamos a generar con un bloque dinamico, lo encapsulamos en un array
            #           metric_stat = (
            #             i.metric_stat != null ? 
            #               [
            #                 merge(
            #                   i.metric_stat,
            #                   {
            #                     # como dimensions puede ser null, y lo vamos a generar con un bloque dinamico, lo encapsulamos en un array
            #                     dimensions = (
            #                       i.metric_stat.dimensions != null ?
            #                         [
            #                           i.metric_stat.dimensions
            #                         ]
            #                       :
            #                         []
            #                     )
            #                   }
            #                 )
            #               ]
            #             :
            #               []
            #           )
            #         }
            #       )
            #     ]
            #   :
            #     []
            # )

            # este valor es pasado al bloque dinamico customized_metric_specification del recurso aws_autoscaling_policy, donde realmente no queremos proporcionar toda la configuracion, sino simplemente que se de una sola vuelta en caso de que el valor de entrada custom_metrics tenga valor
            # custom_metric_enabled = (
            #   (
            #     value.target_tracking_scaling.custom_metrics != null ?
            #       [1]
            #     :
            #       []
            #   )
            # )
          }
        )
      }
    :
      {}
  )
}