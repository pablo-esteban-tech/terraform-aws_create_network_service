locals {
  ##################################################
  # AUTO SCALING - SCALING - POLICIES - SIMPLE SCALING - OUTPUT
  ##################################################

  # map con las politicas de autoescalado que usan simple_scaling, donde las claves son los nombres completos de dichas politicas (concatenacion del nombre del ASG y el de la politica) y apuntan a los objetos devueltos por los recursos del proveedor AWS, junto con el objeto que representa la alerta de cloudwatch
  output_auto_scaling_policies_simple_scaling_map = {
    for key, value in local.auto_scaling_policies_simple_scaling_map :
    key => merge(
      aws_autoscaling_policy.auto_scaling_policies_simple_scaling[key],
      {
        cloudwatch_alarm = (
          # usamos can() porque en caso de que var.validate_only == true, el map local.auto_scaling_policies_simple_scaling_map no está poblado
          can(local.auto_scaling_policies_simple_scaling_map[key]) ?
            aws_cloudwatch_metric_alarm.auto_scaling_policies_simple_scaling_alarms[
              local.auto_scaling_policies_simple_scaling_map[key].cloudwatch_alarm.name
            ]
          :
            null
        )

        # este es el nombre de la politica, sin incluir el nombre del ASG al que pertenece
        policy_name = aws_autoscaling_policy.auto_scaling_policies_simple_scaling[key].name

        # este es el nombre de la politica, incluyendo el nombre del ASG al que pertenece
        policy_complete_name = key
      }
    )
  }


  # preparacion para local.output_auto_scaling_policies_simple_scaling_per_asg
  __output_auto_scaling_policies_simple_scaling_per_asg = {
    for key, value in local.output_auto_scaling_policies_simple_scaling_map :
    value.autoscaling_group_name => {
      "${value.policy_name}" = local.output_auto_scaling_policies_simple_scaling_map[key]
    }...
  }

  # map similar a local.output_auto_scaling_policies_simple_scaling_map , pero los objetos de las politicas se organizan en un map por cada ASG
  # las claves son los nombres de los ASGs, y apuntan a maps con los nombres cortos de las politicas
  output_auto_scaling_policies_simple_scaling_per_asg = {
    for key, value in local.__output_auto_scaling_policies_simple_scaling_per_asg :
    key => merge(value...)
  }  

  ##################################################
  # AUTO SCALING - SCALING - POLICIES - STEP SCALING - OUTPUT
  ##################################################

  # map con las politicas de autoescalado que usan step_scaling, donde las claves son los nombres completos de dichas politicas (concatenacion del nombre del ASG y el de la politica) y apuntan a los objetos devueltos por los recursos del proveedor AWS, junto con el objeto que representa la alerta de cloudwatch  
  output_auto_scaling_policies_step_scaling_map = {
    for key, value in local.auto_scaling_policies_step_scaling_map :
    key => merge(
      aws_autoscaling_policy.auto_scaling_policies_step_scaling[key],
      {
        cloudwatch_alarm = (
          # usamos can() porque en caso de que var.validate_only == true, el map local.auto_scaling_policies_step_scaling_map no está poblado
          can(local.auto_scaling_policies_step_scaling_map[key]) ?
            aws_cloudwatch_metric_alarm.auto_scaling_policies_step_scaling_alarms[
              local.auto_scaling_policies_step_scaling_map[key].cloudwatch_alarm.name
            ]
          :
            null
        )

        # este es el nombre de la politica, sin incluir el nombre del ASG al que pertenece
        policy_name = aws_autoscaling_policy.auto_scaling_policies_step_scaling[key].name

        # este es el nombre de la politica, incluyendo el nombre del ASG al que pertenece
        policy_complete_name = key
      }
    )
  }


  # preparacion para local.output_auto_scaling_policies_step_scaling_per_asg
  __output_auto_scaling_policies_step_scaling_per_asg = {
    for key, value in local.output_auto_scaling_policies_step_scaling_map :
    value.autoscaling_group_name => {
      "${value.policy_name}" = local.output_auto_scaling_policies_step_scaling_map[key]
    }...
  }

  # map similar a local.output_auto_scaling_policies_step_scaling_map , pero los objetos de las politicas se organizan en un map por cada ASG
  # las claves son los nombres de los ASGs, y apuntan a maps con los nombres cortos de las politicas
  output_auto_scaling_policies_step_scaling_per_asg = {
    for key, value in local.__output_auto_scaling_policies_step_scaling_per_asg :
    key => merge(value...)
  }


  ##################################################
  # AUTO SCALING - SCALING - POLICIES - TARGET TRACKING SCALING - OUTPUT
  ##################################################

  # map con las politicas de autoescalado que usan target_tracking_scaling, donde las claves son los nombres completos de dichas politicas (concatenacion del nombre del ASG y el de la politica) y apuntan a los objetos devueltos por los recursos del proveedor AWS 
  output_auto_scaling_policies_target_tracking_scaling_map = {
    for key, value in local.auto_scaling_policies_target_tracking_scaling_map :
    key => merge(
      aws_autoscaling_policy.auto_scaling_policies_target_tracking_scaling[key],
      {
        # este es el nombre de la politica, sin incluir el nombre del ASG al que pertenece
        policy_name = aws_autoscaling_policy.auto_scaling_policies_target_tracking_scaling[key].name

        # este es el nombre de la politica, incluyendo el nombre del ASG al que pertenece
        policy_complete_name = key
      }
    )
  }

  # preparacion para local.output_auto_scaling_policies_target_tracking_scaling_per_asg
  __output_auto_scaling_policies_target_tracking_scaling_per_asg = {
    for key, value in local.output_auto_scaling_policies_target_tracking_scaling_map :
    value.autoscaling_group_name => {
      "${value.policy_name}" = local.output_auto_scaling_policies_target_tracking_scaling_map[key]
    }...
  }

  # map similar a local.output_auto_scaling_policies_target_tracking_scaling_map , pero los objetos de las politicas se organizan en un map por cada ASG
  # las claves son los nombres de los ASGs, y apuntan a maps con los nombres cortos de las politicas
  output_auto_scaling_policies_target_tracking_scaling_per_asg = {
    for key, value in local.__output_auto_scaling_policies_target_tracking_scaling_per_asg :
    key => merge(value...)
  }

  ##################################################
  # AUTO SCALING - SCALING - POLICIES - ALL - OUTPUT
  ##################################################

  # map con todas las politicas de autoescalado, donde las claves son los nombres completos de cada politica (incluyendo el nombre del ASG), y apuntan a objetos creados en los outputs para cada tipo de poltica 
  output_auto_scaling_policies_map = merge(
    local.output_auto_scaling_policies_simple_scaling_map,
    local.output_auto_scaling_policies_step_scaling_map,
    local.output_auto_scaling_policies_target_tracking_scaling_map,
  )

  # map donde las claves son los nombres de los ASGs, y apuntan a un objeto donde se organizan las políticas por tipo (simple_scaling, step_scaling, target_tracking_scaling). Cada propiedad de dicho objeto apunta a las politicas del ASG en cuestion del tipo que se trate
  output_auto_scaling_policies_per_asg_classified = {
    for key, value in var.auto_scaling_config :
    key => {
      simple_scaling = (
        # como es posible que unASG no tenga politicas de un cierto tipo concreto, y por tanto su nombre no aparece en este map del que se obtiene el valor, primero es necesario comprobar si el nombre del ASG aparece
        contains(
          keys(local.output_auto_scaling_policies_simple_scaling_per_asg),
          key
        ) ?
          local.output_auto_scaling_policies_simple_scaling_per_asg[key]
        :
          null
      )

      step_scaling = (
        # como es posible que unASG no tenga politicas de un cierto tipo concreto, y por tanto su nombre no aparece en este map del que se obtiene el valor, primero es necesario comprobar si el nombre del ASG aparece
        contains(
          keys(local.output_auto_scaling_policies_step_scaling_per_asg),
          key
        ) ?
          local.output_auto_scaling_policies_step_scaling_per_asg[key]
        :
          null
      )

      target_tracking_scaling = (
        # como es posible que unASG no tenga politicas de un cierto tipo concreto, y por tanto su nombre no aparece en este map del que se obtiene el valor, primero es necesario comprobar si el nombre del ASG aparece
        contains(
          keys(local.output_auto_scaling_policies_target_tracking_scaling_per_asg),
          key
        ) ?
          local.output_auto_scaling_policies_target_tracking_scaling_per_asg[key]
        :
          null
      )
    }
  }

  output_auto_scaling_policies_per_asg = {
    for key, value in local.output_auto_scaling_policies_per_asg_classified :
    key => merge(
      value.simple_scaling,
      value.step_scaling,
      value.target_tracking_scaling,
    )
  }

}