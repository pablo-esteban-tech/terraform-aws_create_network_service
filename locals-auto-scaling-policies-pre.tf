locals {
  ##################################################
  # AUTO SCALING - SCALING - POLICIES - SIMPLE SCALING
  ##################################################

  # map donde se almacenan todas las politicas de autoescalado que utilizan simple scaling. Las claves son los nombres de los ASGs, que apuntan a maps con las politicas, organizadas por nombre
  __auto_scaling_policies_simple_scaling_per_asg = {
    for key, value in var.auto_scaling_config :
    key => {
      for key_pol, value_pol in value.policies.auto_scaling_policies :
      key_pol => value_pol
      if (
        (
          value_pol.simple_scaling != null
        )
      )
    }
  }

  # map que almacena las politicas de autoescalado de tipo simple scaling, donde las claves son una concatenacion: <nombre_asg>_<nombre_politica>
  __auto_scaling_policies_simple_scaling_map = merge([
    for key, value in local.__auto_scaling_policies_simple_scaling_per_asg : 
    {
      for key_pol, value_pol in value : 
      "${
        join(
          "_",
          [
            key,
            key_pol
          ]
        )
      }" => merge(
        value_pol,
        {
          auto_scaling_group_name = key
          policy_name = key_pol
        }
      )
    }
  ]...)

  ##################################################
  # AUTO SCALING - SCALING - POLICIES - STEP SCALING
  ##################################################

  # map donde se almacenan todas las politicas de autoescalado que utilizan step scaling. Las claves son los nombres de los ASGs, que apuntan a maps con las politicas, organizadas por nombre
  __auto_scaling_policies_step_scaling_per_asg = {
    for key, value in var.auto_scaling_config :
    key => {
      for key_pol, value_pol in value.policies.auto_scaling_policies :
      key_pol => value_pol
      if (
        (
          value_pol.step_scaling != null
        )
      )
    }
  }

  # map que almacena las politicas de autoescalado de tipo step scaling, donde las claves son una concatenacion: <nombre_asg>_<nombre_politica>
  __auto_scaling_policies_step_scaling_map = merge([
    for key, value in local.__auto_scaling_policies_step_scaling_per_asg : 
    {
      for key_pol, value_pol in value : 
      "${
        join(
          "_",
          [
            key,
            key_pol
          ]
        )
      }" => merge(
        value_pol,
        {
          auto_scaling_group_name = key
          policy_name = key_pol
        }
      )
    }
  ]...)

  ##################################################
  # AUTO SCALING - SCALING - POLICIES - TARGET TRACKING SCALING
  ##################################################

  # map donde se almacenan todas las politicas de autoescalado que utilizan target tracking scaling. Las claves son los nombres de los ASGs, que apuntan a maps con las politicas, organizadas por nombre
  __auto_scaling_policies_target_tracking_scaling_per_asg = {
    for key, value in var.auto_scaling_config :
    key => {
      for key_pol, value_pol in value.policies.auto_scaling_policies :
      key_pol => value_pol
      if (
        (
          value_pol.target_tracking_scaling != null
        )
      )
    }
  }

  # map que almacena las politicas de autoescalado de tipo target tracking scaling, donde las claves son una concatenacion: <nombre_asg>_<nombre_politica>
  __auto_scaling_policies_target_tracking_scaling_map = merge([
    for key, value in local.__auto_scaling_policies_target_tracking_scaling_per_asg : 
    {
      for key_pol, value_pol in value : 
      "${
        join(
          "_",
          [
            key,
            key_pol
          ]
        )
      }" => merge(
        value_pol,
        {
          auto_scaling_group_name = key
          policy_name = key_pol
        }
      )
    }
  ]...)

  # map donde se almacenan las politicas de autoescalado que utilizan target tracking scaling, solamente las que usan predefined_metric . Las claves son los nombres de los ASGs, que apuntan a maps con las politicas, organizadas por nombre
  __auto_scaling_policies_target_tracking_scaling_predefined_metrics_per_asg = {
    for key, value in local.__auto_scaling_policies_target_tracking_scaling_per_asg : 
    key => {
      for key_pol, value_pol in value :
      key_pol => value_pol 
      if (
        value_pol.target_tracking_scaling.predefined_metric != null
      )
    }
  }

  # map que almacena las politicas de autoescalado de tipo target tracking scaling que utilizan predefined_metric, donde las claves son una concatenacion: <nombre_asg>_<nombre_politica>
  __auto_scaling_policies_target_tracking_scaling_predefined_metrics_map = {
    for key, value in local.__auto_scaling_policies_target_tracking_scaling_map : 
    key => value 
    if (
      value.target_tracking_scaling.predefined_metric != null
    )
  }

  # map donde se almacenan las politicas de autoescalado que utilizan target tracking scaling, solamente las que usan custom_metrics . Las claves son los nombres de los ASGs, que apuntan a maps con las politicas, organizadas por nombre
  __auto_scaling_policies_target_tracking_scaling_custom_metrics_per_asg = {
    for key, value in local.__auto_scaling_policies_target_tracking_scaling_per_asg : 
    key => {
      for key_pol, value_pol in value :
      key_pol => value_pol 
      if (
        value_pol.target_tracking_scaling.custom_metrics != null
      )
    }
  }

  # map que almacena las politicas de autoescalado de tipo target tracking scaling que utilizan custom_metrics, donde las claves son una concatenacion: <nombre_asg>_<nombre_politica>
  __auto_scaling_policies_target_tracking_scaling_custom_metrics_map = {
    for key, value in local.__auto_scaling_policies_target_tracking_scaling_map : 
    key => value 
    if (
      value.target_tracking_scaling.custom_metrics != null
    )
  }
}