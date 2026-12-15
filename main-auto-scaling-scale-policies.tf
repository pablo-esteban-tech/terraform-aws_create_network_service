##################################################
# AUTO SCALING - SCALING - POLICIES - SIMPLE SCALING
##################################################

resource "aws_autoscaling_policy" "auto_scaling_policies_simple_scaling" {
  depends_on = [ 
    null_resource.pre_check_main_auto_scaling_complement
  ]

  for_each = local.auto_scaling_policies_simple_scaling_map

  ##################################################
  # GENERAL
  ##################################################

  name = each.value.policy_name 
  autoscaling_group_name = each.value.auto_scaling_group_name

  enabled = each.value.enabled
  policy_type = each.value.policy_type

  estimated_instance_warmup = each.value.instance_warmup
  cooldown = each.value.secs_between_scaling_actions

  ##################################################
  # ADJUSTMENT
  ##################################################

  scaling_adjustment = each.value.adjustment.value
  adjustment_type = each.value.adjustment.type 
  min_adjustment_magnitude = each.value.adjustment.min_magnitude
}

##################################################
# AUTO SCALING - SCALING - POLICIES - SIMPLE SCALING - CLOUDWATCH ALARM
##################################################

resource "aws_cloudwatch_metric_alarm" "auto_scaling_policies_simple_scaling_alarms" {
  depends_on = [ 
    null_resource.pre_check_main_auto_scaling_policies_simple_scaling_alarms
  ]

  for_each = local.auto_scaling_policies_simple_scaling_alarms_map

  ##################################################
  # GENERAL
  ##################################################

  alarm_name = each.key 
  alarm_description = each.value.description

  threshold = each.value.threshold
  comparison_operator = each.value.comparison_operator
  evaluation_periods = each.value.evaluation_periods

  ##################################################
  # LINKED ACTIONS
  ##################################################

  actions_enabled = each.value.actions_enabled

  # se enlaza la politica de autoescalado con la alarma
  # aunque lo habitual seria haber obtenido el ARN en un valor local y pasarselo directamente al recurso, en lugar de realizar computaciones aqu, como el ARN solo se conoce tras el apply, haria que buena parte de los valores fueran desconocidos hasta despues del apply
  # esa ha sido tambien la razon por la que los recursos para crear alarmas para simple y step scaling están separados
  alarm_actions = [
    aws_autoscaling_policy.auto_scaling_policies_simple_scaling[
      each.value.asg_pol_combined_name
    ].arn
  ]

  # opcionalmente se enlaza la politica de autoescalado a esta accion
  # aunque lo habitual seria haber obtenido el ARN en un valor local y pasarselo directamente al recurso, en lugar de realizar computaciones aqu, como el ARN solo se conoce tras el apply, haria que buena parte de los valores fueran desconocidos hasta despues del apply
  # esa ha sido tambien la razon por la que los recursos para crear alarmas para simple y step scaling están separados
  insufficient_data_actions = (
    each.value.actions_linked.insufficient_data ?
      [
        aws_autoscaling_policy.auto_scaling_policies_simple_scaling[
          each.value.asg_pol_combined_name
        ].arn
      ]
    :
      []
  )

  # opcionalmente se enlaza la politica de autoescalado a esta accion
  # aunque lo habitual seria haber obtenido el ARN en un valor local y pasarselo directamente al recurso, en lugar de realizar computaciones aqu, como el ARN solo se conoce tras el apply, haria que buena parte de los valores fueran desconocidos hasta despues del apply
  # esa ha sido tambien la razon por la que los recursos para crear alarmas para simple y step scaling están separados
  ok_actions = (
    each.value.actions_linked.ok ?
      [
        aws_autoscaling_policy.auto_scaling_policies_simple_scaling[
          each.value.asg_pol_combined_name
        ].arn
      ]
    :
      []
  )

  ##################################################
  # METRICS
  ##################################################

  dynamic "metric_query" {
    for_each = each.value.custom_metrics

    content {
      id = metric_query.value.id
      label = metric_query.value.label

      return_data = metric_query.value.return_data

      expression = metric_query.value.expression

      dynamic "metric" {
        for_each = metric_query.value.metric_stat

        content {          
          stat = metric.value.stat
          namespace = metric.value.namespace
          metric_name = metric.value.metric_name 
          period = metric.value.period
          unit = metric.value.unit          
          dimensions = metric.value.dimensions
        }
      }
    }
  }

  ##################################################
  # MISC
  ##################################################

  tags = each.value.tags
}

##################################################
# AUTO SCALING - SCALING - POLICIES - STEP SCALING
##################################################

resource "aws_autoscaling_policy" "auto_scaling_policies_step_scaling" {
  depends_on = [ 
    null_resource.pre_check_main_auto_scaling_complement
  ]

  for_each = local.auto_scaling_policies_step_scaling_map

  ##################################################
  # GENERAL
  ##################################################

  name = each.value.policy_name
  autoscaling_group_name = each.value.auto_scaling_group_name

  enabled = each.value.enabled
  policy_type = each.value.policy_type

  estimated_instance_warmup = each.value.instance_warmup

  ##################################################
  # ADJUSTMENT
  ##################################################

  dynamic "step_adjustment" {
    for_each = each.value.adjustment.steps

    content {
      scaling_adjustment = step_adjustment.value.value
      metric_interval_lower_bound = step_adjustment.value.lower_bound
      metric_interval_upper_bound = step_adjustment.value.upper_bound
    }
  }

  adjustment_type = each.value.adjustment.type 
  min_adjustment_magnitude = each.value.adjustment.min_magnitude
}

##################################################
# AUTO SCALING - SCALING - POLICIES - STEP SCALING - CLOUDWATCH ALARM
##################################################

resource "aws_cloudwatch_metric_alarm" "auto_scaling_policies_step_scaling_alarms" {
  depends_on = [
    null_resource.pre_check_main_auto_scaling_policies_step_scaling_alarms
  ]

  for_each = local.auto_scaling_policies_step_scaling_alarms_map

  ##################################################
  # GENERAL
  ##################################################

  alarm_name = each.key 
  alarm_description = each.value.description

  threshold = each.value.threshold
  comparison_operator = each.value.comparison_operator
  evaluation_periods = each.value.evaluation_periods

  ##################################################
  # LINKED ACTIONS
  ##################################################

  actions_enabled = each.value.actions_enabled

  # se enlaza la politica de autoescalado con la alarma
  # aunque lo habitual seria haber obtenido el ARN en un valor local y pasarselo directamente al recurso, en lugar de realizar computaciones aqu, como el ARN solo se conoce tras el apply, haria que buena parte de los valores fueran desconocidos hasta despues del apply
  # esa ha sido tambien la razon por la que los recursos para crear alarmas para simple y step scaling están separados
  alarm_actions = [
    aws_autoscaling_policy.auto_scaling_policies_step_scaling[
      each.value.asg_pol_combined_name
    ].arn
  ]

  # opcionalmente se enlaza la politica de autoescalado a esta accion
  # aunque lo habitual seria haber obtenido el ARN en un valor local y pasarselo directamente al recurso, en lugar de realizar computaciones aqu, como el ARN solo se conoce tras el apply, haria que buena parte de los valores fueran desconocidos hasta despues del apply
  # esa ha sido tambien la razon por la que los recursos para crear alarmas para simple y step scaling están separados
  insufficient_data_actions = (
    each.value.actions_linked.insufficient_data ?
      [
        aws_autoscaling_policy.auto_scaling_policies_step_scaling[
          each.value.asg_pol_combined_name
        ].arn
      ]
    :
      []
  )

  # opcionalmente se enlaza la politica de autoescalado a esta accion
  # aunque lo habitual seria haber obtenido el ARN en un valor local y pasarselo directamente al recurso, en lugar de realizar computaciones aqu, como el ARN solo se conoce tras el apply, haria que buena parte de los valores fueran desconocidos hasta despues del apply
  # esa ha sido tambien la razon por la que los recursos para crear alarmas para simple y step scaling están separados
  ok_actions = (
    each.value.actions_linked.ok ?
      [
        aws_autoscaling_policy.auto_scaling_policies_step_scaling[
          each.value.asg_pol_combined_name
        ].arn
      ]
    :
      []
  )

  ##################################################
  # METRICS
  ##################################################

  dynamic "metric_query" {
    for_each = each.value.custom_metrics

    content {
      id = metric_query.value.id
      label = metric_query.value.label

      return_data = metric_query.value.return_data

      expression = metric_query.value.expression

      dynamic "metric" {
        for_each = metric_query.value.metric_stat

        content {          
          stat = metric.value.stat
          namespace = metric.value.namespace
          metric_name = metric.value.metric_name 
          period = metric.value.period
          unit = metric.value.unit          
          dimensions = metric.value.dimensions
        }
      }
    }
  }

  ##################################################
  # MISC
  ##################################################

  tags = each.value.tags
}


##################################################
# AUTO SCALING - SCALING - POLICIES - TARGET TRACKING SCALING
##################################################

resource "aws_autoscaling_policy" "auto_scaling_policies_target_tracking_scaling" {
  depends_on = [ 
    null_resource.pre_check_main_auto_scaling_complement
  ]

  for_each = local.auto_scaling_policies_target_tracking_scaling_map

  ##################################################
  # GENERAL
  ##################################################

  name = each.value.policy_name
  autoscaling_group_name = each.value.auto_scaling_group_name

  enabled = each.value.enabled
  policy_type = each.value.policy_type

  estimated_instance_warmup = each.value.instance_warmup

  target_tracking_configuration {
    target_value = each.value.target_value
    disable_scale_in = each.value.disable_scale_in

    ##################################################
    # PREDEFINED METRIC
    ##################################################

    dynamic "predefined_metric_specification" {
      for_each =  each.value.predefined_metric

      content {
        predefined_metric_type = predefined_metric_specification.value.type

        # en el caso de target tracking scaling este valor es opcional, en otros casos no
        # computamos este valor aqui en el recurso porque requiere de los ARNs de los otros recursos, y esa informacion solo esta disponible en el apply
        resource_label = (
          predefined_metric_specification.value.resource_label != null ?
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
                          predefined_metric_specification.value.resource_label.load_balancer_name
                        ].arn
                      )[5]
                    )[i]
                  ]
                ),
                # obtener la 2da porcion del ARN del target group
                split(
                  ":",
                  aws_lb_target_group.target_groups[
                    predefined_metric_specification.value.resource_label.target_group_name
                  ].arn
                )[5]
              ]
            )
          :
            null
        )
      }
    }

    ##################################################
    # CUSTOM METRIC
    ##################################################

    dynamic "customized_metric_specification" {
      for_each =  each.value.custom_metric_enabled

      content {
        dynamic "metrics" {
          for_each = each.value.custom_metrics

          content {
            id = metrics.value.id
            label = metrics.value.label 
            return_data = metrics.value.return_data

            expression = metrics.value.expression

            dynamic "metric_stat" {
              for_each = metrics.value.metric_stat

              content {
                stat = metric_stat.value.stat 
                period = metric_stat.value.period

                metric {
                  metric_name = metric_stat.value.metric_name
                  namespace = metric_stat.value.namespace 
                  
                  dynamic "dimensions" {
                    for_each = metric_stat.value.dimensions

                    content {
                      name = metric_stat.value.dimensions[0].name
                      value = metric_stat.value.dimensions[0].value
                    }
                  }
                }
              }
            }
          }
        }
      }
    }
  }  
}
