##################################################
# AUTO SCALING - SCALING - POLICIES - PREDICTIVE SCALING
##################################################

resource "aws_autoscaling_policy" "auto_scaling_policies_predictive_scaling" {
  depends_on = [ 
    null_resource.pre_check_main_auto_scaling_complement
  ]

  for_each = local.auto_scaling_policies_predictive_scaling_map 

  ##################################################
  # GENERAL
  ##################################################

  name = each.value.policy_name
  autoscaling_group_name = each.value.auto_scaling_group_name

  enabled = each.value.enabled
  policy_type = each.value.policy_type

  estimated_instance_warmup = each.value.instance_warmup

  ##################################################
  # PREDICTIVE SCALING CONFIG
  ##################################################

  predictive_scaling_configuration {
    mode = each.value.mode

    max_capacity_breach_behavior = each.value.forecast_reaching_max_capacity.behavior

    max_capacity_buffer = each.value.forecast_reaching_max_capacity.buffer

    metric_specification {
      target_value = each.value.metric_config.target_value

      ##################################################
      # PREDICTIVE SCALING CONFIG - LOAD SPEC
      ##################################################

      dynamic "customized_load_metric_specification" {
        for_each = each.value.metric_config.load_spec.customized_load_metric_specification_enabled

        content {
          dynamic "metric_data_queries" {
            for_each = each.value.metric_config.load_spec.custom_data_queries

            content {
              id = metric_data_queries.value.id
              label = metric_data_queries.value.label
              
              return_data = metric_data_queries.value.return_data

              expression = metric_data_queries.value.expression

              dynamic "metric_stat" {
                for_each = metric_data_queries.value.metric_stat

                content {
                  stat = metric_stat.value.stat
                  unit = metric_stat.value.unit

                  metric {
                    metric_name = metric_stat.value.metric_name
                    namespace = metric_stat.value.namespace

                    dynamic "dimensions" {
                      for_each = metric_stat.value.dimensions

                      content {
                        name = dimensions.value.name
                        value = dimensions.value.value
                      }
                    }
                  }
                }
              }
            }
          }
        }
      }

      dynamic "predefined_load_metric_specification" {
        for_each = each.value.metric_config.load_spec.predefined

        content {
          predefined_metric_type = predefined_load_metric_specification.value.metric_type

          # computamos este valor aqui en el recurso porque requiere de los ARNs de los otros recursos, y esa informacion solo esta disponible en el apply
          resource_label = (
            join(
              "/",
              # obtener la 2da porcion del ARN del load balancer
              [
                # obtener la 2da porcion del ARN del load balancer, primero se separa por el separador : y luego por /
                join(
                  "/",
                  [
                    for i in range(1,4) :
                    split(
                      "/",
                      split(
                        ":",
                        local.__output_load_balancers_map[
                          predefined_load_metric_specification.value.resource_label.load_balancer_name
                        ].arn
                      )[5]
                    )[i]
                  ]
                ),
                # obtener la 2da porcion del ARN del target group
                split(
                  ":",
                  aws_lb_target_group.target_groups[
                    predefined_load_metric_specification.value.resource_label.target_group_name
                  ].arn
                )[5]
              ]
            )
          )
        }
      }

      ##################################################
      # PREDICTIVE SCALING CONFIG - SCALING SPEC
      ##################################################

      dynamic "customized_scaling_metric_specification" {
        for_each = each.value.metric_config.scaling_spec.customized_scaling_metric_specification_enabled

        content {
          dynamic "metric_data_queries" {
            for_each = each.value.metric_config.scaling_spec.custom_data_queries

            content {
              id = metric_data_queries.value.id
              label = metric_data_queries.value.label
              
              return_data = metric_data_queries.value.return_data

              expression = metric_data_queries.value.expression

              dynamic "metric_stat" {
                for_each = metric_data_queries.value.metric_stat

                content {
                  stat = metric_stat.value.stat
                  unit = metric_stat.value.unit

                  metric {
                    metric_name = metric_stat.value.metric_name
                    namespace = metric_stat.value.namespace

                    dynamic "dimensions" {
                      for_each = metric_stat.value.dimensions

                      content {
                        name = dimensions.value.name
                        value = dimensions.value.value
                      }
                    }
                  }
                }
              }
            }
          }
        }
      }

      dynamic "predefined_scaling_metric_specification" {
        for_each = each.value.metric_config.scaling_spec.predefined

        content {
          predefined_metric_type = predefined_scaling_metric_specification.value.metric_type

          # computamos este valor aqui en el recurso porque requiere de los ARNs de los otros recursos, y esa informacion solo esta disponible en el apply
          resource_label = (
            join(
              "/",
              # obtener la 2da porcion del ARN del load balancer
              [
                # obtener la 2da porcion del ARN del load balancer, primero se separa por el separador : y luego por /
                join(
                  "/",
                  [
                    for i in range(1,4) :
                    split(
                      "/",
                      split(
                        ":",
                        local.__output_load_balancers_map[
                          predefined_scaling_metric_specification.value.resource_label.load_balancer_name
                        ].arn
                      )[5]
                    )[i]
                  ]
                ),
                # obtener la 2da porcion del ARN del target group
                split(
                  ":",
                  aws_lb_target_group.target_groups[
                    predefined_scaling_metric_specification.value.resource_label.target_group_name
                  ].arn
                )[5]
              ]
            )
          )
        }
      }

      ##################################################
      # PREDICTIVE SCALING CONFIG - PAIR SPEC
      ##################################################

      dynamic "predefined_metric_pair_specification" {
        for_each = each.value.metric_config.pair_spec

        content {
          predefined_metric_type = predefined_metric_pair_specification.value.metric_type

          # computamos este valor aqui en el recurso porque requiere de los ARNs de los otros recursos, y esa informacion solo esta disponible en el apply
          resource_label = (
            join(
              "/",
              # obtener la 2da porcion del ARN del load balancer
              [
                # obtener la 2da porcion del ARN del load balancer, primero se separa por el separador : y luego por /
                join(
                  "/",
                  [
                    for i in range(1,4) :
                    split(
                      "/",
                      split(
                        ":",
                        local.__output_load_balancers_map[
                          predefined_metric_pair_specification.value.resource_label.load_balancer_name
                        ].arn
                      )[5]
                    )[i]
                  ]
                ),
                # obtener la 2da porcion del ARN del target group
                split(
                  ":",
                  aws_lb_target_group.target_groups[
                    predefined_metric_pair_specification.value.resource_label.target_group_name
                  ].arn
                )[5]
              ]
            )
          )
        }
      }
    }
  }  
}
